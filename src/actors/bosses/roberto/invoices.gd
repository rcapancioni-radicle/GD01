extends BossState
## "Fattura in arrivo!": invoices rain down on the arena (phase 2).

const COUNT := 8


func enter(data: Dictionary = {}) -> void:
	super(data)
	var b := boss
	b.play_animation(&"tell")
	b.say("BOSS_ROBERTO_INVOICE")
	for i in COUNT:
		var p := BossProjectile.make("invoice")
		p.fall_gravity = 260.0
		p.velocity = Vector2(b.rng.randf_range(-20.0, 20.0), 20.0)
		var x := b.arena.position.x + 24.0 + b.rng.randf() * (b.arena.size.x - 48.0)
		b.spawn_later(p, Vector2(x, b.arena.position.y + 20.0), b.timed(0.22 * i + 0.3))


func physics_update(delta: float) -> void:
	time += delta
	settle(delta)
	if time >= boss.timed(0.22 * COUNT + 1.2):
		back_to_idle()
