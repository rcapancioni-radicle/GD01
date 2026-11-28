extends BossState
## "La logica sta nel DB": the Database pulls the client toward Angelo.

const DURATION := 2.6
const PULL := 75.0


func enter(data: Dictionary = {}) -> void:
	super(data)
	boss.play_animation(&"pull")
	boss.say("BOSS_ANGELO_LOGIC")
	AudioManager.sfx(&"select_beam")


func physics_update(delta: float) -> void:
	var b := boss
	settle(delta)
	var p := b.player()
	if p and not p.is_dead() and elapsed > 0.3:
		var toward := signf(b.global_position.x - p.global_position.x)
		p.push(toward * PULL * (1.3 if b.phase == 2 else 1.0))
		if int(elapsed * 20.0) % 3 == 0:
			Fx.dust(b, p.global_position + Vector2(-toward * 12, -10))
	if elapsed >= DURATION:
		back_to_idle()
