extends EnemyState
## Pause between throws.

const DURATION := 1.4


func enter(_data: Dictionary = {}) -> void:
	enemy.sprite.play(&"walk")
	enemy.sprite.pause()


func physics_update(delta: float) -> void:
	enemy.brake(delta)
	ground_physics(delta)
	if elapsed >= DURATION:
		finish(&"Watch")
