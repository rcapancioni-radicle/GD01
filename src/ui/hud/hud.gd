class_name Hud
extends CanvasLayer
## In-game HUD: energy, lives (backups), badges, SELECT, deadline, hi score,
## score, budget, data %; banners (COMMIT, ROLLBACK...), the dialogue box,
## the end-of-level tally, the pause menu (with options), the CONTINUE screen,
## and the player's state in debug builds.

## CONTINUE screen outcome.
signal continue_chosen
signal continue_expired
## Pause menu: back to the title requested.
signal quit_to_title_requested

const PIP_SIZE := Vector2(6, 6)
const PIP_FULL := Color(1, 1, 1, 1)
const PIP_EMPTY := Color(1, 1, 1, 0.2)
const DEADLINE_WARNING := 30
const WARNING_COLOR := Color("#FF9A3C")
const BANNER_SECONDS := 1.2
const DIALOGUE_SECONDS := 4.5
const TYPEWRITER_CPS := 40.0
const CONTINUE_SECONDS := 9

var _player: Player
var _banner_tween: Tween
var _dialogue_tween: Tween
var _pause_menu: PanelContainer
var _pause_list: MenuList
var _options: OptionsPanel
var _continue_panel: PanelContainer
var _continue_count: Label
var _continue_prompt: Label
var _continue_left: int = 0
var _continue_timer: Timer
var _boss_box: VBoxContainer
var _boss_name: Label
var _boss_fill: ColorRect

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
	_energy_label.text = tr("HUD_ENERGY")
	_pause_label.text = tr("HUD_PAUSE")
	_pause_label.visible = false
	_banner.visible = false
	_dialogue.visible = false
	_tally.visible = false
	_deadline.visible = false
	_debug.visible = OS.is_debug_build()
	_hi.text = tr("HUD_HI") % SaveManager.top_score()
	_select.text = tr("HUD_SELECT")
	_select.visible = false
	_combo.visible = false
	EventBus.combo_changed.connect(_on_combo_changed)
	_build_pause_menu()
	_build_continue_screen()
	_build_boss_bar()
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


func bind_player(player: Player) -> void:
	_player = player
	player.health_changed.connect(_on_health_changed)
	_on_health_changed(player.health.current, player.health.max_health)


func set_deadline_visible(shown: bool) -> void:
	_deadline.visible = shown


func _process(_delta: float) -> void:
	if _player == null:
		return
	if _debug.visible:
		_debug.text = String(_player.state_machine.current_state_name())
	_select.visible = _player.has_select()
	_select.modulate = Color("#38C8E0") if _player.can_select() else Color(1, 1, 1, 0.35)


func _unhandled_input(event: InputEvent) -> void:
	if _continue_panel.visible:
		_handle_continue_input(event)
		return
	if event.is_action_pressed(&"pause") and _pause_menu.visible:
		close_pause_menu()
		get_viewport().set_input_as_handled()
	# Open the pause menu only if nobody else paused the game (store, continue...).
	elif event.is_action_pressed(&"pause") and not get_tree().paused and not _tally.visible:
		open_pause_menu()
		get_viewport().set_input_as_handled()


# --- Pause menu ---

func open_pause_menu() -> void:
	get_tree().paused = true
	_pause_menu.visible = true
	_pause_list.active = true
	_pause_list.index = 0
	_pause_list.refresh()


func close_pause_menu() -> void:
	_pause_menu.visible = false
	_pause_list.active = false
	_pause_label.visible = false
	get_tree().paused = false


func is_pause_menu_open() -> bool:
	return _pause_menu.visible


func pause_menu() -> MenuList:
	return _pause_list


func _build_pause_menu() -> void:
	_pause_menu = _panel(Vector2(112, 80), Vector2(160, 64))
	_pause_list = MenuList.new()
	_pause_list.active = false
	_pause_menu.add_child(_pause_list)
	_pause_list.set_rows([
		func() -> String: return tr("MENU_RESUME"),
		func() -> String: return tr("MENU_OPTIONS"),
		func() -> String: return tr("MENU_TO_TITLE"),
	] as Array[Callable])
	_pause_list.chosen.connect(_on_pause_chosen)
	_pause_list.cancelled.connect(close_pause_menu)
	_options = OptionsPanel.new()
	_options.visible = false
	_options.position = Vector2(56, 48)
	add_child(_options)
	_options.closed.connect(func() -> void:
		_pause_menu.visible = true
		_pause_list.active = true)


func _on_pause_chosen(row: int) -> void:
	match row:
		0:
			close_pause_menu()
		1:
			_pause_list.active = false
			_pause_menu.visible = false
			_options.open()
		2:
			close_pause_menu()
			quit_to_title_requested.emit()


# --- CONTINUE ---

## Coin-op "CONTINUE? 9..0". Pauses the game until chosen or expired.
func show_continue() -> void:
	get_tree().paused = true
	_continue_left = CONTINUE_SECONDS
	_continue_panel.visible = true
	_refresh_continue()
	_continue_timer.start(1.0)


func is_continue_visible() -> bool:
	return _continue_panel.visible


func continue_seconds_left() -> int:
	return _continue_left


## Accepts the continue if allowed (credit or free play). Exposed for tests.
func try_continue() -> bool:
	if not _continue_panel.visible or not GameManager.can_start():
		AudioManager.sfx(&"denied")
		return false
	if not GameManager.config.free_play:
		GameManager.credits -= 1
		EventBus.credits_changed.emit(GameManager.credits)
	_hide_continue()
	AudioManager.sfx(&"menu_confirm")
	continue_chosen.emit()
	return true


func _build_continue_screen() -> void:
	_continue_panel = _panel(Vector2(112, 56), Vector2(160, 96))
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override(&"separation", 8)
	_continue_panel.add_child(box)
	var title := Label.new()
	title.text = tr("CONTINUE_TITLE")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_continue_count = Label.new()
	_continue_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_continue_count.add_theme_font_size_override(&"font_size", 32)
	_continue_count.add_theme_color_override(&"font_color", Color("#AF2318"))
	box.add_child(_continue_count)
	_continue_prompt = Label.new()
	_continue_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_continue_prompt)
	_continue_timer = Timer.new()
	_continue_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_continue_timer)
	_continue_timer.timeout.connect(_on_continue_tick)


func _refresh_continue() -> void:
	_continue_count.text = str(_continue_left)
	_continue_prompt.text = tr("TITLE_PRESS_START") if GameManager.can_start() else tr("TITLE_INSERT_COIN")


func _on_continue_tick() -> void:
	_continue_left -= 1
	if _continue_left < 0:
		_hide_continue()
		continue_expired.emit()
		return
	AudioManager.sfx(&"deadline_tick")
	_refresh_continue()


func _handle_continue_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"insert_coin"):
		GameManager.insert_coin()
		AudioManager.sfx(&"coin_insert")
		_refresh_continue()
	elif event.is_action_pressed(&"start") or event.is_action_pressed(&"ui_accept"):
		try_continue()
	else:
		return
	get_viewport().set_input_as_handled()


func _hide_continue() -> void:
	_continue_timer.stop()
	_continue_panel.visible = false
	get_tree().paused = false


func _panel(at: Vector2, size: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.063, 0.078, 0.122, 0.95)
	style.border_color = Color("#AF2318")
	style.set_border_width_all(1)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override(&"panel", style)
	panel.position = at
	panel.custom_minimum_size = size
	panel.visible = false
	add_child(panel)
	return panel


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


# --- Boss bar ---

func _build_boss_bar() -> void:
	_boss_box = VBoxContainer.new()
	_boss_box.position = Vector2(92, 36)
	_boss_box.visible = false
	add_child(_boss_box)
	_boss_name = Label.new()
	_boss_name.add_theme_color_override(&"font_color", Color("#AF2318"))
	_boss_box.add_child(_boss_name)
	var frame := ColorRect.new()
	frame.color = Color("#101420")
	frame.custom_minimum_size = Vector2(200, 6)
	_boss_box.add_child(frame)
	_boss_fill = ColorRect.new()
	_boss_fill.color = Color("#AF2318")
	_boss_fill.size = Vector2(200, 6)
	frame.add_child(_boss_fill)
	EventBus.boss_started.connect(_on_boss_started)
	EventBus.boss_health_changed.connect(_on_boss_health_changed)


func _on_boss_started(title: String, _maximum: int) -> void:
	_boss_name.text = title
	_boss_fill.size.x = 200.0
	_boss_box.visible = true


func _on_boss_health_changed(current: int, maximum: int) -> void:
	_boss_fill.size.x = 200.0 * current / maximum
	if current <= 0:
		get_tree().create_timer(1.5).timeout.connect(_boss_box.hide)


func boss_bar_ratio() -> float:
	return _boss_fill.size.x / 200.0 if _boss_box.visible else -1.0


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


func _on_badges_changed(badges: int) -> void:
	_badges.text = tr("HUD_BADGES") % badges
	_badges.visible = badges > 0


func _on_deadline_changed(seconds_left: int) -> void:
	_deadline.text = tr("HUD_DEADLINE") % [seconds_left / 60, seconds_left % 60]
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


func _on_records_changed() -> void:
	_records.text = tr("HUD_RECORDS") % GameManager.records_percent()
