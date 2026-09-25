extends PlayerState
## SELECT (Radicle DB): the client stops and fires a beam along the row.


func enter(_data: Dictionary = {}) -> void:
	player.fire_select()
	player.play_animation(&"attack")


func physics_update(delta: float) -> void:
	var p := player
	p.brake(delta, p.stats.ground_friction)
	if not p.is_on_floor():
		p.apply_gravity(delta)
	p.move()
	if elapsed >= p.stats.select_duration:
		finish(&"Idle" if p.is_on_floor() else &"Air")
