extends PlayerState
## Crouching: lower hurtbox, low swing, "down + jump" drops through platforms.


func enter(_data: Dictionary = {}) -> void:
	player.set_crouching(true)
	player.play_animation(&"crouch")


func exit() -> void:
	player.set_crouching(false)


func physics_update(delta: float) -> void:
	var p := player
	p.update_facing()
	p.brake(delta, p.stats.ground_friction)
	p.apply_gravity(delta)
	p.move()

	if not p.is_on_floor():
		finish(&"Air")
	elif p.input.attack_pressed:
		finish(&"Attack", {"crouch": true})
	elif p.input.jump_pressed and p.is_on_platform():
		p.drop_through()
		finish(&"Air")
	elif p.try_jump():
		finish(&"Air")
	elif not p.input.wants_down():
		finish(&"Idle")
