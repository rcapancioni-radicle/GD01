extends BossState
## Upselling: "…e ci mettiamo anche il CRM?" Two modules chase the client.

const MODULES: Array[String] = ["+CRM", "+ERP"]


func enter(data: Dictionary = {}) -> void:
	super(data)
	var b := boss
	b.face_player()
	b.play_animation(&"attack")
	b.say("BOSS_ROBERTO_UPSELL")
	for i in MODULES.size():
		var p := BossProjectile.make(MODULES[i], Color("#FFE27A"))
		p.velocity = Vector2(b.facing * 80.0 * b.speed, -60.0 + i * 120.0)
		p.homing_turn = 2.4
		p.lifetime = 3.5
		p.breaks_on_world = false
		b.spawn(p, b.global_position + Vector2(b.facing * 24, -60))
	AudioManager.sfx(&"coin_insert")


func physics_update(delta: float) -> void:
	time += delta
	settle(delta)
	if time >= boss.timed(1.0):
		back_to_idle()
