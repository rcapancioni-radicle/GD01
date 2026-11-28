extends Node
## Visual check of one COMMESSA chunk: start + the chunk + Store, the camera on the chunk.
## godot --path . res://tests/visual/chunk_preview.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 90 -- steam_hall

const LEVEL := preload("res://src/level/commessa/commessa_level.tscn")


func _ready() -> void:
	var args := OS.get_cmdline_user_args()
	var id := args[0] if not args.is_empty() else "steam_hall"
	var config: CommessaConfig = CommessaConfig.default().duplicate()
	config.middle_chunks = [id] as Array[String]
	config.middle_per_phase = [1] as Array[int]
	GameManager.reset_run()
	var run := CommessaRun.create(config, 1, false)
	run.triangle = config.triangles[0]
	run.project = null
	GameManager.commessa = run
	var level: CommessaLevel = LEVEL.instantiate()
	level.config = config
	level.end_of_level_side_effects = false
	add_child(level)
	await get_tree().physics_frame
	level.player.health.invulnerable = true
	level.player.use_device_input = false
	level.player.input = PlayerInput.new()
	level.player.global_position = level.map.cell_bottom_center(Vector2i(25 + 12, 12))
	level.player.get_node("Camera").reset_smoothing()
