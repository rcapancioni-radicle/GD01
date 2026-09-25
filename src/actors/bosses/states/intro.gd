extends BossState
## The pre-fight line, then the fight begins.

const DURATION := 2.2


func enter(data: Dictionary = {}) -> void:
	super(data)
	var b := boss
	b.face_player()
	b.play_animation(&"tell")
	EventBus.dialogue_requested.emit(tr(b.title_key), tr(b.intro_key))
	AudioManager.music(&"boss")


func physics_update(delta: float) -> void:
	time += delta
	settle(delta)
	if time >= DURATION:
		boss.contact_hitbox.activate()
		back_to_idle()
