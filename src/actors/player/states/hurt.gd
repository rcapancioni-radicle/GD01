extends PlayerState
## Knocked back after a hit; no control for `hurt_time`.


func enter(data: Dictionary = {}) -> void:
	var p := player
	var direction: float = data.get("direction", -p.facing)
	var strength: float = data.get("strength", 1.0)
	p.velocity = Vector2(direction * p.stats.knockback.x, p.stats.knockback.y) * strength
	p.melee_hitbox.deactivate()
	p.play_animation(&"hurt")


func physics_update(delta: float) -> void:
	var p := player
	p.brake(delta, p.stats.ground_friction * 0.2)
	p.apply_gravity(delta)
	p.move()
	if elapsed >= p.stats.hurt_time:
		finish(&"Idle" if p.is_on_floor() else &"Air")
