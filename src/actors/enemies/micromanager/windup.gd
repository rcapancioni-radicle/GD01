extends EnemyState
## The tell: stops, "HAI UN MINUTO?", trembles... then grabs.

const DURATION := 0.4

var _time: float = 0.0


func enter(_data: Dictionary = {}) -> void:
	var e := enemy
	_time = 0.0
	e.velocity.x = 0.0
	e.sprite.play(&"walk")
	e.sprite.pause()
	e.say(e.data.bubble_key)


func exit() -> void:
	enemy.sprite.position.x = 0.0


func physics_update(delta: float) -> void:
	var e := enemy
	_time += delta
	e.sprite.position.x = 1.0 if int(_time * 30.0) % 2 == 0 else 0.0
	ground_physics(delta)
	if _time >= DURATION:
		finish(&"Grab")
