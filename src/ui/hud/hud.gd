class_name Hud
extends CanvasLayer
## Minimal in-game HUD (full coin-op HUD in M4): energy pips, score, pause,
## and the player's current state in debug builds.

const PIP_SIZE := Vector2(6, 6)
const PIP_FULL := Color(1, 1, 1, 1)
const PIP_EMPTY := Color(1, 1, 1, 0.2)

var _player: Player

@onready var _energy_label: Label = %EnergyLabel
@onready var _pips: HBoxContainer = %Pips
@onready var _score: Label = %Score
@onready var _budget: Label = %Budget
@onready var _records: Label = %Records
@onready var _pause_label: Label = %PauseLabel
@onready var _debug: Label = %Debug


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_energy_label.text = tr("HUD_ENERGY")
	_pause_label.text = tr("HUD_PAUSE")
	_pause_label.visible = false
	_debug.visible = OS.is_debug_build()
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.budget_changed.connect(_on_budget_changed)
	EventBus.records_changed.connect(_on_records_changed.unbind(2))
	_on_score_changed(GameManager.score)
	_on_budget_changed(GameManager.budget)
	_on_records_changed()


func bind_player(player: Player) -> void:
	_player = player
	player.health_changed.connect(_on_health_changed)
	_on_health_changed(player.health.current, player.health.max_health)


func _process(_delta: float) -> void:
	if _debug.visible and _player:
		_debug.text = String(_player.state_machine.current_state_name())


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"pause"):
		get_tree().paused = not get_tree().paused
		_pause_label.visible = get_tree().paused
		get_viewport().set_input_as_handled()


func _on_health_changed(current: int, maximum: int) -> void:
	while _pips.get_child_count() < maximum:
		var pip := ColorRect.new()
		pip.custom_minimum_size = PIP_SIZE
		_pips.add_child(pip)
	for i in _pips.get_child_count():
		var pip := _pips.get_child(i) as ColorRect
		pip.visible = i < maximum
		pip.color = PIP_FULL if i < current else PIP_EMPTY


func _on_score_changed(score: int) -> void:
	_score.text = tr("HUD_SCORE") % score


func _on_budget_changed(budget: int) -> void:
	_budget.text = tr("HUD_BUDGET") % budget


func _on_records_changed() -> void:
	_records.text = tr("HUD_RECORDS") % GameManager.records_percent()
