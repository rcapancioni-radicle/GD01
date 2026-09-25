extends PlayerState
## On a ladder: no gravity, one-way platforms ignored so the ladder can pass
## through them. Exits at the top (standing on it), at the bottom, or by jumping.


func enter(_data: Dictionary = {}) -> void:
	var p := player
	p.velocity = Vector2.ZERO
	p.snap_to_ladder()
	p.set_platform_collision(false)
	p.play_animation(&"climb")


func exit() -> void:
	player.set_platform_collision(true)


func physics_update(_delta: float) -> void:
	var p := player
	if p.ladder == null:
		finish(&"Air")
		return
	if p.input.jump_pressed:
		p.velocity.x = p.input.move.x * p.stats.ladder_jump_speed
		p.start_jump(0.5)
		finish(&"Air")
		return

	var vertical := p.input.move.y
	p.velocity = Vector2(0.0, vertical * p.stats.climb_speed)
	p.move()
	if vertical != 0.0:
		p.play_animation(&"climb")
	else:
		p.sprite.pause()

	if vertical < 0.0 and p.global_position.y <= p.ladder.top_y():
		p.global_position.y = p.ladder.top_y()
		p.velocity = Vector2.ZERO
		finish(&"Idle")
	elif vertical > 0.0 and p.is_on_floor():
		finish(&"Idle")
