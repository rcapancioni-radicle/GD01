extends BossState
## Between attacks: faces the client, breathes, then picks the next attack.

const TAUNT_CHANCE := 0.25


func enter(data: Dictionary = {}) -> void:
	super(data)
	boss.play_animation(&"idle")
	if boss.rng.randf() < TAUNT_CHANCE:
		boss.taunt()


func physics_update(delta: float) -> void:
	var b := boss
	time += delta
	b.face_player()
	settle(delta)
	if time >= b.timed(b.idle_time * (0.75 if b.phase == 2 else 1.0)) and b.has_live_player():
		finish(b.next_attack())
