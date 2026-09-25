extends EnemyState
## Pause between throws.

const DURATION := 1.4

var _time: float = 0.0


func enter(_data: Dictionary = {}) -> void:
	_time = 0.0
	enemy.sprite.play(&"walk")
	enemy.sprite.pause()


func physics_update(delta: float) -> void:
	_time += delta
	enemy.brake(delta)
	ground_physics(delta)
	if _time >= DURATION:
		finish(&"Watch")
