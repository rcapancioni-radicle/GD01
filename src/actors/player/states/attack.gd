extends PlayerState
## Briefcase swing + business card throw (Black Tiger style: both at once).
## Grounded attacks commit (the client stops); airborne ones keep momentum.

var _crouch: bool = false
var _thrown: bool = false


func enter(data: Dictionary = {}) -> void:
	_thrown = false
	_crouch = data.get("crouch", false)
	player.set_crouching(_crouch)
	player.play_animation(&"crouch_attack" if _crouch else &"attack")
	AudioManager.sfx(&"swing", 0.08)


func exit() -> void:
	player.melee_hitbox.deactivate()
	if _crouch:
		player.set_crouching(false)


func physics_update(delta: float) -> void:
	var p := player
	var s := p.stats

	var in_window := elapsed >= s.melee_active_start and elapsed < s.melee_active_end
	if in_window and not p.melee_hitbox.active:
		p.melee_hitbox.activate()
	elif not in_window and p.melee_hitbox.active:
		p.melee_hitbox.deactivate()
	if not _thrown and elapsed >= s.card_throw_time:
		_thrown = true
		if p.can_throw_card():
			p.throw_card()

	if p.is_on_floor():
		p.brake(delta, s.ground_friction)
	else:
		p.move_horizontal(delta, s.air_accel, s.air_accel * 0.5)
	p.apply_gravity(delta)
	p.move()

	if elapsed >= s.attack_duration:
		if not p.is_on_floor():
			finish(&"Air")
		elif _crouch and p.input.wants_down():
			finish(&"Crouch")
		else:
			finish(&"Idle")
