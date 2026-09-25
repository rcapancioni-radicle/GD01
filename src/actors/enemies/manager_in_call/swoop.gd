extends EnemyState
## Dives toward the client along an arc: forward at constant speed while the
## height follows sin(pi * t), reaching the client's chest mid-way.

const DURATION := 1.3
const TARGET_HEIGHT := 22.0
const BUBBLE_CHANCE := 0.5

var _time: float = 0.0
var _start: Vector2
var _target_y: float
var _direction: int = 1


func enter(_data: Dictionary = {}) -> void:
	var e := enemy
	_time = 0.0
	_start = e.global_position
	_direction = e.direction_to_player()
	e.set_facing(_direction)
	var p := e.player()
	_target_y = p.global_position.y - TARGET_HEIGHT if p else _start.y
	AudioManager.sfx(&"swoop")
	if e.rng.randf() < BUBBLE_CHANCE:
		e.say(e.data.bubble_key)


func physics_update(delta: float) -> void:
	var e := enemy
	_time += delta
	var k := clampf(_time / DURATION, 0.0, 1.0)
	e.global_position = Vector2(
		_start.x + _direction * e.data.chase_speed * _time,
		lerpf(_start.y, _target_y, sin(PI * k)))
	if k >= 1.0:
		finish(&"Return")
