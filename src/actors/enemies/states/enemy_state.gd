class_name EnemyState
extends State
## Base for enemy states.

var enemy: Enemy:
	get:
		return actor as Enemy


## Standard ground physics: gravity + move.
func ground_physics(delta: float) -> void:
	enemy.apply_gravity(delta)
	enemy.move_and_slide()
