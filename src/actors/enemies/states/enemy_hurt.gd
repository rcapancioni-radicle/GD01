extends EnemyState
## Short stagger with knockback, then back to `return_state`.

const KNOCKBACK := Vector2(70.0, -60.0)

@export var return_state: StringName = &"Chase"

var _time: float = 0.0


func enter(data: Dictionary = {}) -> void:
	var e := enemy
	_time = 0.0
	var strength: float = data.get("strength", 1.0) * e.data.knockback_scale
	e.velocity = Vector2(data.get("direction", -e.facing) * KNOCKBACK.x, KNOCKBACK.y if not e.data.flying else 0.0) * strength
	e.contact_hitbox.deactivate()
	e.play_animation(&"hurt")


func exit() -> void:
	enemy.contact_hitbox.activate()


func physics_update(delta: float) -> void:
	var e := enemy
	_time += delta
	e.brake(delta, 300.0)
	if e.data.flying:
		e.velocity.y = move_toward(e.velocity.y, 0.0, 300.0 * delta)
	ground_physics(delta)
	if _time >= e.data.hurt_time:
		finish(return_state)
