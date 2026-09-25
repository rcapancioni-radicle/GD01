extends EnemyState
## The tell: raises the spreadsheet, then throws a fan of three sheets.

const DURATION := 0.45
const BUBBLE_CHANCE := 0.35
const SHEET_SCENE := preload("res://src/actors/projectiles/excel_sheet.tscn")
## Fan of launch velocities (x is multiplied by facing): high lob, mid, low fast.
const FAN: Array[Vector2] = [Vector2(95, -210), Vector2(130, -140), Vector2(165, -70)]

var _time: float = 0.0


func enter(_data: Dictionary = {}) -> void:
	var e := enemy
	_time = 0.0
	e.velocity.x = 0.0
	e.face_player()
	e.play_animation(&"attack")
	if e.rng.randf() < BUBBLE_CHANCE:
		e.say(e.data.bubble_key)


func physics_update(delta: float) -> void:
	var e := enemy
	_time += delta
	ground_physics(delta)
	if _time >= DURATION:
		_throw()
		finish(&"Cooldown")


func _throw() -> void:
	var e := enemy
	var hand: Marker2D = e.get_node("%Hand")
	AudioManager.sfx(&"throw", 0.1)
	for launch in FAN:
		var sheet: ExcelSheet = SHEET_SCENE.instantiate()
		sheet.velocity = Vector2(launch.x * e.facing, launch.y)
		e.get_parent().add_child(sheet)
		sheet.global_position = hand.global_position
