class_name BossState
extends State
## Base for boss states, with common helpers (time in State.elapsed).

var boss: Boss:
	get:
		return actor as Boss


## Standard physics: gravity, brake, move.
func settle(delta: float) -> void:
	var b := boss
	b.apply_gravity(delta)
	b.brake(delta, 500.0)
	b.move_and_slide()


func back_to_idle() -> void:
	finish(&"Idle")
