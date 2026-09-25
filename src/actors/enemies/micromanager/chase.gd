extends EnemyState
## Follows the client closely (he always needs "just a minute").

const GIVE_UP_FACTOR := 1.5


func enter(_data: Dictionary = {}) -> void:
	enemy.play_animation(&"walk")
	enemy.sprite.speed_scale = 1.8


func exit() -> void:
	enemy.sprite.speed_scale = 1.0


func physics_update(delta: float) -> void:
	var e := enemy
	if not e.player_in_range(e.data.detection_range * GIVE_UP_FACTOR):
		finish(&"Patrol")
		return
	e.face_player()
	if absf(e.vector_to_player().x) <= e.data.attack_range:
		finish(&"Windup")
		return
	if e.blocked_ahead():
		e.brake(delta)
	else:
		e.walk(e.data.chase_speed)
	ground_physics(delta)
