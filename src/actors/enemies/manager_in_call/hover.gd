extends EnemyState
## Floats around its anchor (the spawn point) waiting for the client.

const BOB_AMPLITUDE := 4.0
const BOB_SPEED := 3.0
const MIN_HOVER := 1.8
const VERTICAL_REACH := 140.0

var _time: float = 0.0


func enter(_data: Dictionary = {}) -> void:
	_time = 0.0
	enemy.play_animation(&"fly")


func physics_update(delta: float) -> void:
	var e := enemy
	_time += delta
	e.global_position.y = e.spawn_position.y + sin(_time * BOB_SPEED) * BOB_AMPLITUDE
	if not e.has_live_player():
		return
	e.face_player()
	var v := e.vector_to_player()
	if _time >= MIN_HOVER and absf(v.x) <= e.data.detection_range and v.y > -16.0 and v.y < VERTICAL_REACH:
		finish(&"Swoop")
