extends Node
## Visual check for M3: visits the key spots of level 1 (one second each).
## godot --path . res://tests/visual/level1_tour.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 800
## Frame N*60 + 55 shows stop N.

const LEVEL := preload("res://src/level/level_1/level_1.tscn")
## Stops in cell coordinates (feet on the cell bottom).
const STOPS: Array[Vector2i] = [
	Vector2i(3, 12), Vector2i(31, 7), Vector2i(43, 12), Vector2i(62, 12),
	Vector2i(89, 6), Vector2i(101, 12), Vector2i(121, 12), Vector2i(130, 10),
	Vector2i(157, 4), Vector2i(169, 12), Vector2i(192, 12), Vector2i(204, 12),
]

var level: Level


func _ready() -> void:
	level = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child(level)
	level.player.health.invulnerable = true
	var steps: Array[Dictionary] = []
	for stop in STOPS:
		steps.append({"t": 1.0, "call": _teleport.bind(level.map.cell_bottom_center(stop))})
	var timeline := InputTimeline.new()
	add_child(timeline)
	timeline.start(level.player, steps)


func _teleport(to: Vector2) -> void:
	level.player.global_position = to
	level.player.velocity = Vector2.ZERO
	level.player.get_node("Camera").reset_smoothing()
