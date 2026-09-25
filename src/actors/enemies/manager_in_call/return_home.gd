extends EnemyState
## Flies back to its anchor, then hovers again.

const SPEED := 70.0


func enter(_data: Dictionary = {}) -> void:
	enemy.play_animation(&"fly")


func physics_update(delta: float) -> void:
	var e := enemy
	e.set_facing(1 if e.spawn_position.x >= e.global_position.x else -1)
	e.global_position = e.global_position.move_toward(e.spawn_position, SPEED * delta)
	if e.global_position.distance_to(e.spawn_position) < 1.0:
		finish(&"Hover")
