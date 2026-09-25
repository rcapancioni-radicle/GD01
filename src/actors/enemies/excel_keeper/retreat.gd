extends EnemyState
## Walks away from the client for a moment (unless cornered), then aims.

const DURATION := 0.6

var _time: float = 0.0


func enter(_data: Dictionary = {}) -> void:
	var e := enemy
	_time = 0.0
	e.set_facing(-e.direction_to_player())
	e.play_animation(&"walk")


func physics_update(delta: float) -> void:
	var e := enemy
	_time += delta
	if e.blocked_ahead():
		e.brake(delta)
	else:
		e.walk(e.data.move_speed)
	ground_physics(delta)
	if _time >= DURATION or e.blocked_ahead():
		e.face_player()
		finish(&"Aim")
