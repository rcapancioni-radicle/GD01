extends Node
## Visual check of MIGRAZIONE IN 90 SECONDI: the start (goal banner, hints), the restore
## check filling, then the results with the share menu.
## godot --path . res://tests/visual/migration_tour.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 420

const LEVEL := preload("res://src/level/migration/migration_level.tscn")

var level: MigrationLevel
var _frame: int = 0


func _ready() -> void:
	GameManager.reset_run()
	GameManager.config.share_on_desktop = true   # show the share rows (this run only)
	SaveManager.save_path = "user://migration_tour_save.json"
	level = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child(level)
	await get_tree().physics_frame
	level.player.health.invulnerable = true
	level.player.use_device_input = false
	level.player.input = PlayerInput.new()


func _physics_process(_delta: float) -> void:
	_frame += 1
	match _frame:
		150:
			level.player.global_position = level.map.cell_bottom_center(Vector2i(49, 12))
			level.player.get_node("Camera").reset_smoothing()
		330:
			level.complete()
			level.hud.hide_tally()
			level._after_tally()
