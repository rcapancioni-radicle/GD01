class_name Hud
extends CanvasLayer
## In-game HUD, kept minimal (play-tested on phones: "too much information"): energy
## and score always; the deadline only in its last minute; lives, budget and data %
## pop up for a moment when they change; badges, SELECT and combo only when they
## matter. Banners (COMMIT, ROLLBACK...), the dialogue box and the end-of-level tally. Overlays are components: PauseMenu,
## ContinueScreen, BossBar (this class keeps a small facade over them).

## CONTINUE screen outcome.
signal continue_chosen
signal continue_expired
## Pause menu: back to the title requested.
signal quit_to_title_requested

const PIP_SIZE := Vector2(8, 8)
const PIP_FULL := Color(1, 1, 1, 1)
const PIP_EMPTY := Color(1, 1, 1, 0.2)
const DEADLINE_WARNING := 30
## The deadline shows up only in its last minute.
const DEADLINE_SHOWN_FROM := 60
## Seconds a changed counter (lives, budget, data) stays on screen.
const POP_SECONDS := 2.0
const WARNING_COLOR := Palette.DANGER
const BANNER_SECONDS := 1.2
const DIALOGUE_SECONDS := 4.5
const TYPEWRITER_CPS := 40.0

var _player: Player
var _banner_tween: Tween
var _dialogue_tween: Tween
var pause: PauseMenu
var continue_screen: ContinueScreen
var boss_bar: BossBar
var touch_controls: TouchControls
var _deadline_enabled: bool = false
var _pops: Dictionary[Label, Tween] = {}
var _last_budget: int = 0
var _last_records: int = 0

@onready var _energy_label: Label = %EnergyLabel
@onready var _pips: HBoxContainer = %Pips
@onready var _lives: Label = %Lives
@onready var _badges: Label = %Badges
@onready var _deadline: Label = %Deadline
@onready var _score: Label = %Score
@onready var _budget: Label = %Budget
@onready var _records: Label = %Records
@onready var _banner: Label = %Banner
@onready var _dialogue: PanelContainer = %Dialogue
@onready var _speaker: Label = %Speaker
@onready var _line: Label = %Line
@onready var _tally: PanelContainer = %Tally
@onready var _tally_text: Label = %TallyText
@onready var _pause_label: Label = %PauseLabel
@onready var _debug: Label = %Debug
@onready var _hi: Label = %Hi
@onready var _select: Label = %Select
@onready var _combo: Label = %Combo


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_energy_label.visible = false            # the pips say it
	_pips.position.y = 6
	_lives.position.y = 18
	_hi.visible = false                       # the record lives in the leaderboard
	_pause_label.text = tr("HUD_PAUSE")
	_pause_label.visible = false
	_banner.visible = false
	_dialogue.visible = false
	_tally.visible = false
	_deadline.visible = false
	# Promo renders (trailer, social card) pass `-- --no-debug-hud`.
	_debug.visible = OS.is_debug_build() and not "--no-debug-hud" in OS.get_cmdline_user_args()
	_hi.text = tr("HUD_HI") % SaveManager.top_score()
	_select.text = tr("HUD_SELECT")
	_select.visible = false
	_combo.visible = false
	EventBus.combo_changed.connect(_on_combo_changed)
	pause = PauseMenu.new()
	add_child(pause)
	pause.quit_requested.connect(quit_to_title_requested.emit)
	continue_screen = ContinueScreen.new()
	add_child(continue_screen)
	continue_screen.chosen.connect(continue_chosen.emit)
	continue_screen.expired.connect(continue_expired.emit)
	boss_bar = BossBar.new()
	add_child(boss_bar)
	touch_controls = TouchControls.new()
	add_child(touch_controls)
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.budget_changed.connect(_on_budget_changed)
	EventBus.records_changed.connect(_on_records_changed.unbind(2))
	EventBus.lives_changed.connect(_on_lives_changed)
	EventBus.badges_changed.connect(_on_badges_changed)
	EventBus.deadline_changed.connect(_on_deadline_changed)
	EventBus.banner_requested.connect(show_banner)
	EventBus.dialogue_requested.connect(show_dialogue)
	_on_score_changed(GameManager.score)
	_on_budget_changed(GameManager.budget)
	_on_records_changed()
	_on_lives_changed(GameManager.lives)
	_on_badges_changed(GameManager.badges)
	_budget.visible = false
	_records.visible = false


func bind_player(player: Player) -> void:
	_player = player
	player.health_changed.connect(_on_health_changed)
	_on_health_changed(player.health.current, player.health.max_health)


## The level has a deadline: it shows up in its last minute (see _on_deadline_changed).
func set_deadline_visible(shown: bool) -> void:
	_deadline_enabled = shown
	_deadline.visible = false


## Shows a counter for a moment, then fades it out.
func _pop(label: Label) -> void:
	label.visible = true
	label.modulate.a = 1.0
	if _pops.has(label) and _pops[label]:
		_pops[label].kill()
	var tween := create_tween()
	tween.tween_interval(POP_SECONDS)
	tween.tween_property(label, "modulate:a", 0.0, 0.4)
	tween.tween_callback(label.hide)
	_pops[label] = tween


func _process(_delta: float) -> void:
	if _player == null:
		return
	if _debug.visible:
		_debug.text = String(_player.state_machine.current_state_name())
	_select.visible = _player.has_select()
	_select.modulate = Palette.CYAN if _player.can_select() else Color(1, 1, 1, 0.35)


func _unhandled_input(event: InputEvent) -> void:
	if continue_screen.visible:
		if continue_screen.handle(event):
			get_viewport().set_input_as_handled()
		return
	if event.is_action_pressed(&"pause") and pause.is_open():
		pause.close()
		get_viewport().set_input_as_handled()
	# Open the pause menu only if nobody else paused the game (store, continue...).
	elif event.is_action_pressed(&"pause") and not get_tree().paused and not _tally.visible:
		pause.open()
		get_viewport().set_input_as_handled()


# --- Facade over the overlay components (used by Level and tests) ---

func open_pause_menu() -> void:
	pause.open()


func close_pause_menu() -> void:
	pause.close()


func is_pause_menu_open() -> bool:
	return pause.is_open()


func pause_menu() -> MenuList:
	return pause.list


func show_continue() -> void:
	continue_screen.start()


func is_continue_visible() -> bool:
	return continue_screen.visible


func try_continue() -> bool:
	return continue_screen.try_continue()


func boss_bar_ratio() -> float:
	return boss_bar.ratio()


# --- Messages ---

## Big centered word that pops and fades (COMMIT, ROLLBACK, DEADLINE...).
func show_banner(text: String) -> void:
	_banner.text = text
	_banner.visible = true
	_banner.modulate.a = 1.0
	_banner.scale = Vector2(2, 2)
	if _banner_tween:
		_banner_tween.kill()
	_banner_tween = create_tween()
	_banner_tween.tween_property(_banner, "scale", Vector2.ONE, 0.12)
	_banner_tween.tween_interval(BANNER_SECONDS)
	_banner_tween.tween_property(_banner, "modulate:a", 0.0, 0.3)
	_banner_tween.tween_callback(_banner.hide)


func banner_text() -> String:
	return _banner.text if _banner.visible else ""


## Dialogue box at the bottom with a typewriter effect.
func show_dialogue(speaker: String, text: String) -> void:
	_speaker.text = speaker
	_line.text = text
	_line.visible_ratio = 0.0
	_dialogue.visible = true
	if _dialogue_tween:
		_dialogue_tween.kill()
	_dialogue_tween = create_tween()
	_dialogue_tween.tween_property(_line, "visible_ratio", 1.0, text.length() / TYPEWRITER_CPS)
	_dialogue_tween.tween_interval(DIALOGUE_SECONDS)
	_dialogue_tween.tween_callback(_dialogue.hide)


func dialogue_text() -> String:
	return _line.text if _dialogue.visible else ""


func show_tally(result: Dictionary, title: String = "") -> void:
	_dialogue.hide()
	var lines := PackedStringArray([
		title if title != "" else tr("TALLY_TITLE"),
		"",
		"%-18s %6d" % [tr("TALLY_TIME") + " %ds" % result["time_left"], result["time_bonus"]],
		"%-18s %6d" % [tr("TALLY_DATA") % result["data_percent"], result["data_bonus"]],
		"%-18s %6d" % [(tr("TALLY_ICONS") % result["icons"]) + "/%d" % result["icons_total"], result["icon_bonus"]],
		"",
		"%-18s %06d" % [tr("TALLY_TOTAL"), result["score"]],
	])
	_tally_text.text = "\n".join(lines)
	_tally.visible = true


func is_tally_visible() -> bool:
	return _tally.visible


func hide_tally() -> void:
	_tally.visible = false


# --- Counters ---

func _on_health_changed(current: int, maximum: int) -> void:
	while _pips.get_child_count() < maximum:
		var pip := ColorRect.new()
		pip.custom_minimum_size = PIP_SIZE
		_pips.add_child(pip)
	for i in _pips.get_child_count():
		var pip := _pips.get_child(i) as ColorRect
		pip.visible = i < maximum
		pip.color = PIP_FULL if i < current else PIP_EMPTY


func _on_lives_changed(lives: int) -> void:
	_lives.text = tr("HUD_LIVES") % lives
	_pop(_lives)


func _on_badges_changed(badges: int) -> void:
	_badges.text = tr("HUD_BADGES") % badges
	_badges.visible = badges > 0


func _on_deadline_changed(seconds_left: int) -> void:
	_deadline.text = tr("HUD_DEADLINE") % [seconds_left / 60, seconds_left % 60]
	_deadline.visible = _deadline_enabled and seconds_left <= DEADLINE_SHOWN_FROM
	var warning := seconds_left <= DEADLINE_WARNING
	_deadline.modulate = WARNING_COLOR if warning else Color.WHITE
	# Blink in the last seconds.
	_deadline.self_modulate.a = 0.35 if warning and seconds_left % 2 == 1 else 1.0


func _on_combo_changed(hits: int, multiplier: int) -> void:
	_combo.visible = multiplier > 1
	_combo.text = tr("HUD_COMBO") % [multiplier, hits]
	if multiplier > 1 and hits % GameManager.config.combo_step == 0:
		_combo.scale = Vector2(1.5, 1.5)
		create_tween().tween_property(_combo, "scale", Vector2.ONE, 0.15)


func combo_text() -> String:
	return _combo.text if _combo.visible else ""


func _on_score_changed(score: int) -> void:
	_score.text = tr("HUD_SCORE") % score
	if score > SaveManager.top_score():
		_hi.text = tr("HUD_HI") % score


func _on_budget_changed(budget: int) -> void:
	_budget.text = tr("HUD_BUDGET") % budget
	if is_node_ready() and budget != _last_budget:
		_pop(_budget)
	_last_budget = budget


func _on_records_changed() -> void:
	var percent := GameManager.records_percent()
	_records.text = tr("HUD_RECORDS") % percent
	if is_node_ready() and percent > _last_records:
		_pop(_records)
	_last_records = percent
