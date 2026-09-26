extends PlayerState
## Briefcase swing + business card throw (Black Tiger style: both at once).
## Grounded attacks commit (the client stops); airborne ones keep momentum.
## The first moments of a normal swing parry incoming hits; keeping attack held at
## the end goes to Charge. A charged swing is slower, throws no card but fires the
## "proposta irrinunciabile" (see ChargedShot).

var _crouch: bool = false
var _thrown: bool = false
var _charged: bool = false


func enter(data: Dictionary = {}) -> void:
	var p := player
	_thrown = false
	_crouch = data.get("crouch", false)
	_charged = data.get("charged", false)
	p.set_crouching(_crouch)
	p.configure_swing(_charged)
	p.play_animation(&"crouch_attack" if _crouch else &"attack")
	if _charged:
		p.sprite.frame = 1
		AudioManager.sfx(&"heavy_swing", 0.05)
		p.fire_charged_shot(data.get("level", 1))
	else:
		p.open_parry_window()
		AudioManager.sfx(&"swing", 0.08)


func exit() -> void:
	var p := player
	p.melee_hitbox.deactivate()
	p.configure_swing(false)
	if _crouch:
		p.set_crouching(false)


func physics_update(delta: float) -> void:
	var p := player
	var s := p.stats

	var active_end := s.charged_active_end if _charged else s.melee_active_end
	var duration := s.charged_duration if _charged else s.attack_duration
	var in_window := elapsed >= s.melee_active_start and elapsed < active_end
	if in_window and not p.melee_hitbox.active:
		p.melee_hitbox.activate()
	elif not in_window and p.melee_hitbox.active:
		p.melee_hitbox.deactivate()
	if not _thrown and not _charged and elapsed >= s.card_throw_time:
		_thrown = true
		if p.can_throw_card():
			p.throw_card()

	if p.is_on_floor():
		p.brake(delta, s.ground_friction)
	else:
		p.move_horizontal(delta, s.air_accel, s.air_accel * 0.5)
	p.apply_gravity(delta)
	p.move()

	if elapsed >= duration:
		if not _charged and not _crouch and p.input.attack_held:
			finish(&"Charge")
		elif not p.is_on_floor():
			finish(&"Air")
		elif _crouch and p.input.wants_down():
			finish(&"Crouch")
		else:
			finish(&"Idle")
