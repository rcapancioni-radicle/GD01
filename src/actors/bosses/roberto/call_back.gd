extends BossState
## "Ti chiamo io": vanishes and reappears on the other side of the client.

const FADE := 0.3
const AWAY := 0.5

var _moved: bool = false


func enter(data: Dictionary = {}) -> void:
	super(data)
	_moved = false
	boss.say("BOSS_ROBERTO_CALL")
	boss.set_hidden(true)
	boss.contact_hitbox.deactivate()
	AudioManager.sfx(&"swoop")


func exit() -> void:
	boss.set_hidden(false)
	boss.contact_hitbox.activate()
	boss.modulate.a = 1.0


func physics_update(delta: float) -> void:
	var b := boss
	time += delta
	settle(delta)
	b.modulate.a = clampf(1.0 - time / FADE, 0.0, 1.0) if not _moved else clampf((time - FADE - AWAY) / FADE, 0.0, 1.0)
	if not _moved and time >= FADE + AWAY:
		_moved = true
		var p := b.player()
		var side := -signf(p.global_position.x - b.arena_center_x()) if p else 1.0
		b.global_position.x = clampf(b.arena_center_x() + side * b.arena.size.x * 0.35,
				b.arena.position.x + 32.0, b.arena.end.x - 32.0)
		b.face_player()
	if _moved and time >= FADE * 2.0 + AWAY:
		back_to_idle()
