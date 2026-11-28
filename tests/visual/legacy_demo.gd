extends Node
## Visual check of the Legacy machine hall: the player waits by the steam vents and
## the Legacy keeper (level 1, columns 144-175).
## godot --path . res://tests/visual/legacy_demo.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 300

const LEVEL := preload("res://src/level/level_1/level_1.tscn")

var level: Level


func _ready() -> void:
	GameManager.reset_run()
	level = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child(level)
	await get_tree().physics_frame
	level.player.use_device_input = false
	level.player.input = PlayerInput.new()
	level.player.health.invulnerable = true   # a demo, not a fight
	level.player.global_position = level.map.cell_bottom_center(Vector2i(164, 12))
	level.player.get_node("Camera").reset_smoothing()
