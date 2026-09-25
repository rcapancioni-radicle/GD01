extends EnemyState
## Walks back and forth, turning at walls and ledges, until the client shows up.


func enter(_data: Dictionary = {}) -> void:
	enemy.play_animation(&"walk")


func physics_update(delta: float) -> void:
	var e := enemy
	if e.blocked_ahead():
		e.set_facing(-e.facing)
	e.walk(e.data.move_speed)
	ground_physics(delta)
	if e.player_in_range(e.data.detection_range):
		finish(&"Chase")
