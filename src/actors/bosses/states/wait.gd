extends BossState
## Before the fight: idle animation until the client enters the arena.


func enter(data: Dictionary = {}) -> void:
	super(data)
	boss.play_animation(&"idle")
	boss.contact_hitbox.deactivate()


func physics_update(delta: float) -> void:
	settle(delta)
