extends BossState
## Hotfix: Angelo patches himself. Hit him during the short window to cancel it.

const CHANNEL := 1.3
const HEAL := 4

var _hp_at_start: int = 0


func enter(data: Dictionary = {}) -> void:
	super(data)
	var b := boss
	_hp_at_start = b.health.current
	b.play_animation(&"special")  # typing the hotfix
	b.say("BOSS_ANGELO_HOTFIX")
	b.sprite.self_modulate = Palette.GREEN


func exit() -> void:
	boss.sprite.self_modulate = Color.WHITE


func physics_update(delta: float) -> void:
	var b := boss
	settle(delta)
	if b.health.current < _hp_at_start:
		AudioManager.sfx(&"denied")
		back_to_idle()
	elif elapsed >= CHANNEL:
		b.health.heal(HEAL)
		AudioManager.sfx(&"patch")
		Fx.score_popup(b, b.global_position + Vector2(0, -100), "+%d" % HEAL, Palette.GREEN)
		back_to_idle()
