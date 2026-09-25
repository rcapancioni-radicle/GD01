extends PlayerState
## Out of energy: short hop, then `Player.died` after `death_delay`.

var _announced: bool = false


func enter(_data: Dictionary = {}) -> void:
	var p := player
	_announced = false
	p.velocity = Vector2(0.0, p.stats.knockback.y)
	p.melee_hitbox.deactivate()
	p.hurtbox.set_deferred(&"monitoring", false)
	p.set_platform_collision(true)
	p.play_animation(&"hurt")
	AudioManager.sfx(&"death")


func exit() -> void:
	player.hurtbox.set_deferred(&"monitoring", true)


func physics_update(delta: float) -> void:
	var p := player
	p.brake(delta, p.stats.ground_friction)
	p.apply_gravity(delta)
	p.move()
	if not _announced and elapsed >= p.stats.death_delay:
		_announced = true
		p.died.emit()
