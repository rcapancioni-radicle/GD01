class_name CameraShake
extends Node
## Trauma-based shake for the parent Camera2D (offset = max * trauma^2 * noise).
## Registers itself with Juice, so gameplay code just calls Juice.shake(amount).

@export var max_offset: Vector2 = Vector2(6, 4)
## Trauma lost per second.
@export var decay: float = 1.6
@export var noise_speed: float = 40.0

var trauma: float = 0.0

var _camera: Camera2D
var _noise := FastNoiseLite.new()
var _time: float = 0.0


func _ready() -> void:
	_camera = get_parent() as Camera2D
	_noise.seed = 7
	_noise.frequency = 0.5
	Juice.camera_shake = self


func _exit_tree() -> void:
	if Juice.camera_shake == self:
		Juice.camera_shake = null


func add_trauma(amount: float) -> void:
	trauma = clampf(trauma + amount, 0.0, 1.0)


func _process(delta: float) -> void:
	step(delta)


## Advances the shake (exposed for tests).
func step(delta: float) -> void:
	_time += delta * noise_speed
	trauma = maxf(trauma - decay * delta, 0.0)
	if _camera == null:
		return
	var strength := trauma * trauma
	# Whole pixels only, to keep the pixel grid crisp.
	_camera.offset = Vector2(
		roundf(max_offset.x * strength * _noise.get_noise_2d(_time, 0.0)),
		roundf(max_offset.y * strength * _noise.get_noise_2d(0.0, _time)))
