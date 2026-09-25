class_name BossState
extends State
## Base for boss states, with a timer and common helpers.

var time: float = 0.0

var boss: Boss:
	get:
		return actor as Boss


func enter(_data: Dictionary = {}) -> void:
	time = 0.0


## Standard physics: gravity, brake, move.
func settle(delta: float) -> void:
	var b := boss
	b.apply_gravity(delta)
	b.brake(delta, 500.0)
	b.move_and_slide()


func back_to_idle() -> void:
	finish(&"Idle")
