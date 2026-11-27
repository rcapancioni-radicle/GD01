extends Node
## Game feel services: hit stop (brief global freeze) and camera shake.
## Effects that need a scene position (particles, popups) live in Fx.

## Assumed frame rate to convert hit stop seconds into frames (deterministic
## under Movie Maker / fixed fps, where real time is meaningless).
const FRAMES_PER_SECOND := 60.0

## Global switch (tests disable it for frame-exact timing).
var enabled: bool = true
## The active camera's shaker; set by CameraShake when it enters the tree.
var camera_shake: CameraShake

var _stop_frames_left: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


## Freezes the game for `seconds` (overlapping calls keep the longest).
func hit_stop(seconds: float) -> void:
	if not enabled or seconds <= 0.0:
		return
	_stop_frames_left = maxi(_stop_frames_left, ceili(seconds * FRAMES_PER_SECOND))
	Engine.time_scale = 0.0


## Clears any hit stop in progress (used by tests to start from a clean state).
func reset() -> void:
	_stop_frames_left = 0
	Engine.time_scale = 1.0


func is_stopped() -> bool:
	return _stop_frames_left > 0


## Adds camera trauma (0..1). Shake strength grows with trauma squared.
func shake(trauma: float) -> void:
	if enabled and camera_shake:
		camera_shake.add_trauma(trauma)


func _process(_delta: float) -> void:
	if _stop_frames_left > 0:
		_stop_frames_left -= 1
		if _stop_frames_left == 0:
			Engine.time_scale = 1.0
