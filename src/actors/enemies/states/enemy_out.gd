extends EnemyState
## "Out of the meeting": the manager shakes, stops hurting, then vanishes
## in a burst of paper (Enemy.finish_defeat).

const DURATION := 0.35

var _time: float = 0.0


func enter(_data: Dictionary = {}) -> void:
	var e := enemy
	_time = 0.0
	e.velocity = Vector2.ZERO
	e.contact_hitbox.deactivate()
	e.hurtbox.set_deferred(&"monitoring", false)
	e.play_animation(&"hurt")


func physics_update(delta: float) -> void:
	var e := enemy
	_time += delta
	e.sprite.position.x = (1.0 if int(_time * 40.0) % 2 == 0 else -1.0)
	ground_physics(delta)
	if _time >= DURATION:
		e.finish_defeat()
