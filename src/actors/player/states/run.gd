extends PlayerState
## Walking/running on the ground.


func enter(_data: Dictionary = {}) -> void:
	player.play_animation(&"walk")


func physics_update(delta: float) -> void:
	ground_physics(delta)
	if try_ground_transitions():
		return
	if absf(player.input.move.x) <= 0.1 and absf(player.velocity.x) < 1.0:
		finish(&"Idle")
