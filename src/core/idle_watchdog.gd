class_name IdleWatchdog
extends Node
## Kiosk mode: if nobody touches the controls for `limit` seconds during a game
## (someone walked away from the booth), warn, then go back to the title.
## Keeps running while the game is paused (pause menu, store...).

const WARN_BEFORE := 10.0
const AXIS_DEADZONE := 0.4

@export var limit: float = 60.0

var idle: float = 0.0
var _warned: bool = false
var _leaving: bool = false


func _init() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _input(event: InputEvent) -> void:
	var active := event.is_pressed() or (event is InputEventJoypadMotion and absf((event as InputEventJoypadMotion).axis_value) > AXIS_DEADZONE)
	if active and not event is InputEventMouseMotion:
		idle = 0.0
		_warned = false


func _process(delta: float) -> void:
	step(delta)


## Advances the idle time (exposed for tests). Returns true when it gives up.
func step(delta: float) -> bool:
	if limit <= 0.0 or _leaving:
		return false
	idle += delta
	if not _warned and idle >= limit - WARN_BEFORE:
		_warned = true
		EventBus.banner_requested.emit(tr("KIOSK_STILL_THERE"))
		AudioManager.sfx(&"deadline_tick")
	if idle >= limit:
		_leaving = true
		GameManager.attract_mode = false
		AudioManager.music(&"")
		SceneLoader.change_scene(Scenes.TITLE)
		return true
	return false
