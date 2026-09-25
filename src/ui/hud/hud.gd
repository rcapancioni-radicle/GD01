class_name Hud
extends CanvasLayer
## In-game HUD: energy, lives (backups), badges, deadline, score, budget,
## data %; banners (COMMIT, ROLLBACK...), the dialogue box, the end-of-level
## tally, pause, and the player's state in debug builds.

const PIP_SIZE := Vector2(6, 6)
const PIP_FULL := Color(1, 1, 1, 1)
const PIP_EMPTY := Color(1, 1, 1, 0.2)
const DEADLINE_WARNING := 30
const WARNING_COLOR := Color("#FF9A3C")
const BANNER_SECONDS := 1.2
const DIALOGUE_SECONDS := 4.5
const TYPEWRITER_CPS := 40.0

var _player: Player
var _banner_tween: Tween
var _dialogue_tween: Tween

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
	if _debug.visible and _player:
		_debug.text = String(_player.state_machine.current_state_name())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause") and not _tally.visible:
		get_tree().paused = not get_tree().paused
		_pause_label.visible = get_tree().paused
		get_viewport().set_input_as_handled()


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


func show_tally(result: Dictionary) -> void:
	_dialogue.hide()
	var lines := PackedStringArray([
		tr("TALLY_TITLE"),
		"",
		"%-18s %6d" % [tr("TALLY_TIME") + " %ds" % result["time_left"], result["time_bonus"]],
		"%-18s %6d" % [tr("TALLY_DATA") % result["data_percent"], result["data_bonus"]],
		"%-18s %6d" % [(tr("TALLY_ICONS") % result["icons"]) + "/%d" % result["icons_total"], result["icon_bonus"]],
		"",
		"%-18s %06d" % [tr("TALLY_TOTAL"), result["score"]],
		"",
		tr("TALLY_NEXT"),
	])
	_tally_text.text = "\n".join(lines)
	_tally.visible = true


func is_tally_visible() -> bool:
	return _tally.visible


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


func _on_score_changed(score: int) -> void:
	_score.text = tr("HUD_SCORE") % score


func _on_budget_changed(budget: int) -> void:
	_budget.text = tr("HUD_BUDGET") % budget


func _on_records_changed() -> void:
	_records.text = tr("HUD_RECORDS") % GameManager.records_percent()
