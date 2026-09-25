extends PlayerState
## SELECT (Radicle DB): the client stops and fires a beam along the row.

var _time: float = 0.0


func enter(_data: Dictionary = {}) -> void:
	_time = 0.0
	player.fire_select()
	player.play_animation(&"attack")


func physics_update(delta: float) -> void:
	var p := player
	_time += delta
	p.brake(delta, p.stats.ground_friction)
	if not p.is_on_floor():
		p.apply_gravity(delta)
	p.move()
	if _time >= p.stats.select_duration:
		finish(&"Idle" if p.is_on_floor() else &"Air")
