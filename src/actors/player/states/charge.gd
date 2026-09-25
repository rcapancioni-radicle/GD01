extends PlayerState
## Attack kept held after a swing: the briefcase winds up. Released after
## `charge_time` (it glints) it becomes the charged swing: more damage, reach and
## knockback, the Micromanager's weak spot. Released early, nothing happens.

const READY_BLINK_HZ := 20.0
const CHARGE_TINT := Color(1.25, 1.15, 0.9)
const READY_TINT := Color(1.6, 1.4, 0.8)
const WINDUP_FRAME := 0

var _ready_fx: bool = false


func enter(_data: Dictionary = {}) -> void:
	_ready_fx = false
	var p := player
	p.sprite.play(&"attack")
	p.sprite.frame = WINDUP_FRAME
	p.sprite.pause()


func exit() -> void:
	player.sprite.modulate = Color.WHITE
	player.sprite.play()


func is_charged() -> bool:
	return elapsed >= player.stats.charge_time


func physics_update(delta: float) -> void:
	var p := player
	var s := p.stats
	if p.is_on_floor():
		p.brake(delta, s.ground_friction)
	else:
		p.move_horizontal(delta, s.air_accel, s.air_accel * 0.5)
	p.apply_gravity(delta)
	p.move()

	var charged := is_charged()
	if charged and not _ready_fx:
		_ready_fx = true
		AudioManager.sfx(&"charge_ready")
		Fx.sparks(p, p.global_position + Vector2(-p.facing * 8, -30))
	if charged:
		p.sprite.modulate = READY_TINT if int(elapsed * READY_BLINK_HZ) % 2 == 0 else Color.WHITE
	else:
		p.sprite.modulate = Color.WHITE.lerp(CHARGE_TINT, elapsed / s.charge_time)

	if p.wants_dash():
		finish(&"Dash")
	elif not p.input.attack_held:
		if charged:
			finish(&"Attack", {"crouch": false, "charged": true})
		else:
			finish(&"Idle" if p.is_on_floor() else &"Air")
