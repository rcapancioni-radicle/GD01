class_name Crater
extends Node2D
## DROP TABLE: warns, removes a strip of floor tiles (a crater with sparks),
## then restores them. The client can jump out; standing in it hurts.

const WARNING := 0.8
const OPEN := 2.2

var tiles: TileMapLayer
## Cells to drop (a strip of floor, or a whole platform).
var cells: Array[Vector2i] = []
var label_text: String = "DROP TABLE"
## Sparks in the hole (floor craters); platforms just vanish.
var with_sparks: bool = true

var _saved: Dictionary[Vector2i, Vector2i] = {}
var _time: float = 0.0
var _opened: bool = false
var _warning: ColorRect
var _sparks: Hitbox


func _ready() -> void:
	var first := tiles.map_to_local(cells[0]) - Vector2(8, 8)
	_warning = ColorRect.new()
	_warning.color = Palette.DANGER
	_warning.position = first - global_position
	_warning.size = Vector2(cells.size() * 16, 3)
	add_child(_warning)
	_label(label_text, first - global_position + Vector2(cells.size() * 8 - label_text.length() * 4, -12))


func _physics_process(delta: float) -> void:
	_time += delta
	if not _opened:
		_warning.visible = int(_time * 12.0) % 2 == 0
		if _time >= WARNING:
			_open()
	elif _time >= WARNING + OPEN:
		_close()


func _open() -> void:
	_opened = true
	_warning.visible = false
	for cell in cells:
		_saved[cell] = tiles.get_cell_atlas_coords(cell)
		tiles.erase_cell(cell)
	Juice.shake(0.3)
	AudioManager.sfx(&"hit")
	if not with_sparks:
		return
	var first := tiles.map_to_local(cells[0]) - Vector2(8, 8)
	_sparks = Hitbox.new()
	_sparks.collision_layer = PhysicsLayers.ENEMY_HITBOX
	_sparks.repeat_hits = true
	_sparks.parryable = false
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(cells.size() * 16 - 4, 6)
	shape.position = Vector2(cells.size() * 8, 13)
	_sparks.add_child(shape)
	_sparks.position = first - global_position
	add_child(_sparks)
	Fx.sparks(self, first + Vector2(cells.size() * 8, 14))


func _close() -> void:
	for cell in _saved:
		tiles.set_cell(cell, 0, _saved[cell])
	# Lift the client out if the floor comes back under their feet.
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player:
		var top := tiles.map_to_local(cells[0]).y - 8.0
		var left := tiles.map_to_local(cells[0]).x - 8.0
		var right := left + cells.size() * 16.0
		if player.global_position.y > top and player.global_position.x > left and player.global_position.x < right:
			player.global_position.y = top
	queue_free()


func _label(text: String, at: Vector2) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_color_override(&"font_color", Palette.DANGER)
	label.position = at
	add_child(label)
	var tween := label.create_tween()
	tween.tween_property(label, "modulate:a", 0.0, WARNING + 0.4)
