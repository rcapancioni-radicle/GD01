extends Node
## Visual check for M3 rules: badge -> cabinet, COMMIT banner, freeing an icon
## (dialogue box), elevator tally. Frames: ~100 cabinet, ~160 COMMIT, ~290 dialogue, ~420 tally.
## godot --path . res://tests/visual/level1_moments.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 480

const LEVEL := preload("res://src/level/level_1/level_1.tscn")

var level: Level


func _ready() -> void:
	level = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child(level)
	level.player.health.invulnerable = true
	var steps: Array[Dictionary] = [
		{"t": 0.8, "call": _teleport.bind(Vector2i(37, 7))},       # badge on the mezzanine
		{"t": 1.0, "call": _teleport.bind(Vector2i(40, 12))},      # locked cabinet
		{"t": 0.3, "move": Vector2.RIGHT},
		{"t": 1.0, "move": Vector2.RIGHT},                          # on to the COMMIT
		{"t": 0.5, "call": _teleport.bind(Vector2i(90, 6))},       # next to the Visionary
		{"t": 0.3, "attack": true},
		{"t": 1.6},
		{"t": 2.0, "call": _teleport.bind(Vector2i(205, 12))},     # elevator: tally
	]
	var timeline := InputTimeline.new()
	add_child(timeline)
	timeline.start(level.player, steps)


func _teleport(cell: Vector2i) -> void:
	level.player.global_position = level.map.cell_bottom_center(cell)
	level.player.velocity = Vector2.ZERO
	level.player.get_node("Camera").reset_smoothing()
