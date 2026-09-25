extends EnemyState
## Hand on the shoulder: damages and slows the client (see GrabHitbox).

const ACTIVE_TIME := 0.2
const LUNGE_SPEED := 70.0

var _grab: Hitbox


func enter(_data: Dictionary = {}) -> void:
	var e := enemy
	_grab = e.get_node("%GrabHitbox")
	_grab.activate()
	e.velocity.x = e.facing * LUNGE_SPEED
	e.play_animation(&"attack")
	AudioManager.sfx(&"grab")


func exit() -> void:
	_grab.deactivate()


func physics_update(delta: float) -> void:
	var e := enemy
	e.brake(delta, 500.0)
	ground_physics(delta)
	if elapsed >= ACTIVE_TIME:
		finish(&"Recover")
