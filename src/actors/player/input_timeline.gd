class_name InputTimeline
extends Node
## Drives a Player with a scripted input sequence (attract-mode demo, visual checks).
## Each step: { "t": seconds, "move": Vector2, "jump": bool, "attack": bool, "hold": bool,
##              "dash": bool, "call": Callable }
## "jump"/"attack"/"dash" are pressed on the step's first frame; "jump" stays held for the
## step; "hold" keeps attack held for the whole step (charged swing);
## "call" runs once when the step starts (e.g. to reposition actors in a demo).

signal finished

@export var loop: bool = false

var _player: Player
var _steps: Array[Dictionary] = []
var _index: int = 0
var _time: float = 0.0
var _step_started: bool = false


func _init() -> void:
	# Run before the player so the input is ready for its physics frame.
	process_physics_priority = -10


func start(player: Player, steps: Array[Dictionary]) -> void:
	_player = player
	_player.use_device_input = false
	_steps = steps
	_index = 0
	_time = 0.0
	_step_started = false


func is_running() -> bool:
	return _player != null and _index < _steps.size()


func _physics_process(delta: float) -> void:
	if not is_running():
		return
	var step := _steps[_index]
	var input := _player.input
	input.move = step.get("move", Vector2.ZERO)
	input.jump_held = step.get("jump", false)
	input.attack_held = step.get("hold", false)
	if not _step_started:
		_step_started = true
		input.jump_pressed = step.get("jump", false)
		input.attack_pressed = step.get("attack", false)
		input.dash_pressed = step.get("dash", false)
		var callback: Callable = step.get("call", Callable())
		if callback.is_valid():
			callback.call()
	_time += delta
	if _time >= float(step.get("t", 0.0)):
		_time = 0.0
		_step_started = false
		_index += 1
		if _index >= _steps.size():
			if loop:
				_index = 0
			else:
				input.move = Vector2.ZERO
				input.jump_held = false
				input.attack_held = false
				finished.emit()
