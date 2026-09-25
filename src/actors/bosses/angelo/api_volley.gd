extends BossState
## API REST: GET flies out and comes back (boomerang), POST lobs and bursts.

const SHOTS_P1 := 2
const SHOTS_P2 := 3
const INTERVAL := 0.45

var _shots: int = 0
var _fired: int = 0


func enter(data: Dictionary = {}) -> void:
	super(data)
	_fired = 0
	_shots = SHOTS_P2 if boss.phase == 2 else SHOTS_P1
	boss.play_animation(&"tell")


func physics_update(delta: float) -> void:
	var b := boss
	time += delta
	settle(delta)
	b.face_player()
	if _fired < _shots and time >= b.timed(0.35 + _fired * INTERVAL):
		_fire(_fired % 2 == 0)
		_fired += 1
		b.play_animation(&"attack")
	if _fired >= _shots and time >= b.timed(0.35 + _shots * INTERVAL + 0.4):
		back_to_idle()


func _fire(get_request: bool) -> void:
	var b := boss
	var hand := b.global_position + Vector2(b.facing * 20, -60)
	AudioManager.sfx(&"card")
	if get_request:
		var p := BossProjectile.make("GET", Color("#38C8E0"))
		p.velocity = Vector2(b.facing * 170.0 * b.speed, 0)
		p.return_after = 1.1
		p.breaks_on_world = false
		b.spawn(p, hand + Vector2(0, 34))
	else:
		var p := BossProjectile.make("POST", Color("#5CE08A"))
		var dx := clampf(absf(b.vector_to_player().x), 60.0, 220.0)
		p.velocity = Vector2(b.facing * dx * 0.9, -220.0)
		p.fall_gravity = 420.0
		b.spawn(p, hand)
