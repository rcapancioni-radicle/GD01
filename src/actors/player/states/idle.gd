extends PlayerState
## Standing still on the ground.


func enter(_data: Dictionary = {}) -> void:
	player.play_animation(&"idle")


func physics_update(delta: float) -> void:
	ground_physics(delta)
	if try_ground_transitions():
		return
	if absf(player.input.move.x) > 0.1:
		finish(&"Run")
