extends BossState
## Preventivi: a burst of quotes at chest height (crouch or jump).

const SHOTS_P1 := 3
const SHOTS_P2 := 5
const INTERVAL := 0.22

var _shots: int = 0
var _fired: int = 0


func enter(data: Dictionary = {}) -> void:
	super(data)
	_fired = 0
	_shots = SHOTS_P2 if boss.phase == 2 else SHOTS_P1
	boss.play_animation(&"attack")
	boss.say("BOSS_ROBERTO_QUOTE")


func physics_update(delta: float) -> void:
	var b := boss
	time += delta
	settle(delta)
	b.face_player()
	if _fired < _shots and time >= b.timed(0.4 + _fired * INTERVAL):
		_fired += 1
		var p := BossProjectile.make("quote")
		p.velocity = Vector2(b.facing * 200.0 * b.speed, 0)
		b.spawn(p, b.global_position + Vector2(b.facing * 22, -52 + (_fired % 2) * 26))
		AudioManager.sfx(&"throw", 0.1)
	if _fired >= _shots and time >= b.timed(0.4 + _shots * INTERVAL + 0.5):
		back_to_idle()
