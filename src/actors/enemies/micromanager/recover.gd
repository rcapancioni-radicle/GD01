extends EnemyState
## Short pause after a grab: the window to hit back.

const DURATION := 0.6


func enter(_data: Dictionary = {}) -> void:
	enemy.sprite.play(&"walk")
	enemy.sprite.pause()


func physics_update(delta: float) -> void:
	enemy.brake(delta)
	ground_physics(delta)
	if elapsed >= DURATION:
		finish(&"Chase")
