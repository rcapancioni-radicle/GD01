class_name PlayerState
extends State
## Base for the client's states, with shared grounded transitions.

var player: Player:
	get:
		return actor as Player


## Common exits from a grounded state. Returns true if a transition was requested.
func try_ground_transitions() -> bool:
	var p := player
	if not p.is_on_floor() and not p.has_coyote():
		finish(&"Air")
		return true
	if p.wants_dash():
		finish(&"Dash")
		return true
	if p.input.attack_pressed:
		finish(&"Attack", {"crouch": false})
		return true
	if p.input.special_pressed and p.can_select():
		finish(&"Select")
		return true
	if p.input.wants_up() and p.can_climb_up():
		finish(&"Climb")
		return true
	if p.input.wants_down() and p.can_climb_down():
		finish(&"Climb")
		return true
	if p.try_jump():
		finish(&"Air")
		return true
	if p.input.wants_down() and p.is_on_floor():
		finish(&"Crouch")
		return true
	return false


## Standard grounded physics: facing, run/brake, gravity, move.
func ground_physics(delta: float) -> void:
	var p := player
	p.update_facing()
	p.move_horizontal(delta, p.stats.ground_accel, p.stats.ground_friction)
	p.apply_gravity(delta)
	p.move()
