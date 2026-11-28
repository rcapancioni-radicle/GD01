extends BossState
## The partner concedes: last line, stamp (SOFTWARE RILASCIATO / CONTRATTO
## FIRMATO), then Boss.finish_defeat() tells the level.

const DURATION := 2.8

var _done: bool = false


func enter(data: Dictionary = {}) -> void:
	super(data)
	_done = false
	var b := boss
	b.contact_hitbox.deactivate()
	b.hurtbox.set_deferred(&"monitoring", false)
	b.velocity = Vector2.ZERO
	b.play_animation(&"hurt")
	b.face_player()
	Juice.hit_stop(0.15)
	Juice.shake(0.6)
	AudioManager.music(&"")
	AudioManager.sfx(&"enemy_out")
	Fx.paper_burst(b, b.global_position + Vector2(0, -48), 30)
	EventBus.dialogue_requested.emit(tr(b.title_key), tr(b.defeat_key))
	EventBus.banner_requested.emit(tr(b.stamp_key))


func physics_update(delta: float) -> void:
	settle(delta)
	if elapsed >= 0.6:
		boss.play_animation(&"offer")  # the handshake
	if elapsed >= DURATION and not _done:
		_done = true
		boss.finish_defeat()
