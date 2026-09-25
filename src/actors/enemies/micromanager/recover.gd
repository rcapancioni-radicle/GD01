extends EnemyState
## Short pause after a grab: the window to hit back.

const DURATION := 0.6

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
		finish(&"Chase")
