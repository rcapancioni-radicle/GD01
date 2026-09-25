extends PlayerState
## Short burst on the floor or in the air (once per jump), with i-frames: through a
## grab, past a projectile, over a gap. Leaves a trail; can end in a swing.

const TRAIL_EVERY := 3
const WALK_LUNGE_FRAME := 2

var _direction: int = 1


func enter(_data: Dictionary = {}) -> void:
	var p := player
	_direction = p.dash_direction()
	p.set_facing(_direction)
	p.start_dash()
	p.sprite.play(&"walk")
	p.sprite.frame = WALK_LUNGE_FRAME
	p.sprite.pause()


func exit() -> void:
	var p := player
	p.velocity.x = _direction * p.stats.run_speed
	p.sprite.play()


func physics_update(_delta: float) -> void:
	var p := player
	p.velocity = Vector2(_direction * p.stats.dash_speed, 0.0)
	p.move()
	if Engine.get_physics_frames() % TRAIL_EVERY == 0:
		p.spawn_afterimage()
	if p.input.attack_pressed and elapsed >= p.stats.dash_time * 0.5:
		finish(&"Attack", {"crouch": false})
	elif elapsed >= p.stats.dash_time or p.is_on_wall():
		if not p.is_on_floor():
			finish(&"Air")
		else:
			finish(&"Run" if absf(p.input.move.x) > 0.1 else &"Idle")
