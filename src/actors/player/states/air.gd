extends PlayerState
## Jumping or falling. Variable jump height: releasing jump while rising cuts
## the upward speed once. Coyote elapsed allows a late jump after leaving a ledge.

var _cut_done: bool = false


func enter(_data: Dictionary = {}) -> void:
	_cut_done = false
	player.play_animation(&"jump")


func physics_update(delta: float) -> void:
	var p := player
	p.update_facing()
	p.move_horizontal(delta, p.stats.air_accel, p.stats.air_accel * 0.5)
	if p.velocity.y < 0.0 and not p.input.jump_held and not _cut_done:
		p.velocity.y *= p.stats.jump_cut
		_cut_done = true
	p.apply_gravity(delta)
	p.move()

	if p.try_jump():  # coyote jump
		_cut_done = false
		return
	if p.wants_dash():
		finish(&"Dash")
	elif p.input.attack_pressed:
		finish(&"Attack", {"crouch": false})
	elif p.input.special_pressed and p.can_select():
		finish(&"Select")
	elif p.input.wants_up() and p.ladder != null:
		finish(&"Climb")
	elif p.is_on_floor() and p.velocity.y >= 0.0:
		finish(&"Run" if absf(p.input.move.x) > 0.1 else &"Idle")
