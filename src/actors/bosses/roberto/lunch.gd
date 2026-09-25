extends BossState
## Pranzo di lavoro: he sits down, untouchable, and a patch appears for the client.

const DURATION := 2.6


func enter(data: Dictionary = {}) -> void:
	super(data)
	var b := boss
	b.health.invulnerable = true
	b.contact_hitbox.deactivate()
	b.play_animation(&"idle")
	b.sprite.pause()
	b.say("BOSS_ROBERTO_LUNCH")
	Pickup.spawn(&"patch", b.get_parent(), Vector2(b.arena_center_x(), b.arena.position.y + 40.0), b.rng)


func exit() -> void:
	boss.health.invulnerable = false
	boss.contact_hitbox.activate()


func physics_update(delta: float) -> void:
	time += delta
	settle(delta)
	if time >= DURATION:
		back_to_idle()
