extends BossState
## Pranzo di lavoro: he sits down to eat and a patch appears for the client. A
## breather, like the rest pause of a coin-op boss: he doesn't attack and can be hit.

const DURATION := 1.8


func enter(data: Dictionary = {}) -> void:
	super(data)
	var b := boss
	b.contact_hitbox.deactivate()
	b.play_animation(&"special")  # the sandwich
	b.say("BOSS_ROBERTO_LUNCH")
	Pickup.spawn(&"patch", b.get_parent(), Vector2(b.arena_center_x(), b.arena.position.y + 40.0), b.rng)


func exit() -> void:
	boss.contact_hitbox.activate()


func physics_update(delta: float) -> void:
	settle(delta)
	if elapsed >= DURATION:
		back_to_idle()
