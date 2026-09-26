extends PlayerState
## Attack kept held after a swing: the briefcase charges while the client can still
## walk (slower) and jump. Two levels, R-Type style: after `charge_time` it glints
## gold (level 1), after `charge_full_time` white-cyan with sparks (level 2).
## Releasing a charge fires the "proposta irrinunciabile" with a charged swing;
## releasing too early does nothing.

const BLINK_HZ := [0.0, 16.0, 24.0]
const CHARGE_TINT := Color(1.25, 1.15, 0.9)
const LEVEL_TINT := [Color.WHITE, Color(1.6, 1.4, 0.8), Color(1.2, 1.7, 1.9)]
const WINDUP_FRAME := 0
const SPARKS_EVERY := 8

var _level_fx: int = 0


func enter(_data: Dictionary = {}) -> void:
	_level_fx = 0
	_hold_pose()


func exit() -> void:
	player.sprite.modulate = Color.WHITE
	player.sprite.play()


## 0 = not charged yet, 1 = charged, 2 = fully charged.
func level() -> int:
	var s := player.stats
	if elapsed >= s.charge_full_time:
		return 2
	return 1 if elapsed >= s.charge_time else 0


func physics_update(delta: float) -> void:
	var p := player
	var s := p.stats
	p.update_facing()
	if p.is_on_floor():
		p.move_horizontal(delta, s.ground_accel, s.ground_friction, s.charge_move_factor)
	else:
		p.move_horizontal(delta, s.air_accel, s.air_accel * 0.5, s.charge_move_factor)
	p.try_jump()
	p.apply_gravity(delta)
	p.move()
	if p.is_on_floor() and absf(p.velocity.x) > 1.0:
		p.play_animation(&"walk")
	elif not p.is_on_floor():
		p.play_animation(&"jump")
	else:
		_hold_pose()

	var current := level()
	if current > _level_fx:
		_level_fx = current
		AudioManager.sfx(&"charge_full" if current == 2 else &"charge_ready")
		Fx.sparks(p, p.global_position + Vector2(-p.facing * 8, -30))
	if current == 2 and Engine.get_physics_frames() % SPARKS_EVERY == 0:
		Fx.sparks(p, p.global_position + Vector2(p.facing * 6, -24))
	if current > 0:
		var on := int(elapsed * BLINK_HZ[current]) % 2 == 0
		p.sprite.modulate = LEVEL_TINT[current] if on else Color.WHITE
	else:
		p.sprite.modulate = Color.WHITE.lerp(CHARGE_TINT, elapsed / s.charge_time)

	if p.wants_dash():
		finish(&"Dash")
	elif not p.input.attack_held:
		if current > 0:
			finish(&"Attack", {"crouch": false, "charged": true, "level": current})
		else:
			finish(&"Idle" if p.is_on_floor() else &"Air")


func _hold_pose() -> void:
	var p := player
	if p.sprite.animation != &"attack" or p.sprite.is_playing():
		p.sprite.play(&"attack")
		p.sprite.frame = WINDUP_FRAME
		p.sprite.pause()
