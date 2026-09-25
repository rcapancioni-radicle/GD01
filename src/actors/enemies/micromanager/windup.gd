extends EnemyState
## The tell: stops, "HAI UN MINUTO?", trembles... then grabs.

const DURATION := 0.4


func enter(_data: Dictionary = {}) -> void:
	var e := enemy
	e.velocity.x = 0.0
	e.sprite.play(&"walk")
	e.sprite.pause()
	e.say(e.data.bubble_key)


func exit() -> void:
	enemy.sprite.position.x = 0.0


func physics_update(delta: float) -> void:
	var e := enemy
	e.sprite.position.x = 1.0 if int(elapsed * 30.0) % 2 == 0 else 0.0
	ground_physics(delta)
	if elapsed >= DURATION:
		finish(&"Grab")
