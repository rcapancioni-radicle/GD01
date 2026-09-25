extends EnemyState
## Guards his spreadsheet: faces the client, backs off if too close, throws
## when the client is in range.


func enter(_data: Dictionary = {}) -> void:
	enemy.sprite.play(&"walk")
	enemy.sprite.pause()


func physics_update(delta: float) -> void:
	var e := enemy
	e.brake(delta)
	ground_physics(delta)
	if not e.player_in_range(e.data.detection_range):
		return
	e.face_player()
	if absf(e.vector_to_player().x) < e.data.attack_range:
		finish(&"Retreat")
	else:
		finish(&"Aim")
