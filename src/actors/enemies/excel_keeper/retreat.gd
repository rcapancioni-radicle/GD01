extends EnemyState
## Walks away from the client for a moment (unless cornered), then aims.

const DURATION := 0.6


func enter(_data: Dictionary = {}) -> void:
	var e := enemy
	e.set_facing(-e.direction_to_player())
	e.play_animation(&"walk")


func physics_update(delta: float) -> void:
	var e := enemy
	if e.blocked_ahead():
		e.brake(delta)
	else:
		e.walk(e.data.move_speed)
	ground_physics(delta)
	if elapsed >= DURATION or e.blocked_ahead():
		e.face_player()
		finish(&"Aim")
