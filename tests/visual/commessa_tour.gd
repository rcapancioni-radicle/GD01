extends Node
## Visual check of the COMMESSA mode: briefing, a logistics phase (teleporting
## along its chunks), the module choice, the go-live arena and the results.
## godot --path . res://tests/visual/commessa_tour.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 900

const CONFIG := preload("res://src/data/commessa/commessa_config.tres")
const BRIEFING := preload("res://src/ui/commessa/commessa_briefing.tscn")
const LEVEL := preload("res://src/level/commessa/commessa_level.tscn")

var _frame: int = 0
var _screen: Node
var run: CommessaRun


func _ready() -> void:
	SaveManager.save_path = "user://commessa_tour_save.json"   # never touch the real bests
	SaveManager.reset()
	GameManager.reset_run()
	var seed_value := 1
	while true:
		run = CommessaRun.create(CONFIG, seed_value, true)
		if run.sector.id == &"logistics" and run.project.id == &"cloud_migration":
			break
		seed_value += 1
	run.challenge_score = 30000   # as if from a colleague's link
	GameManager.config.share_on_desktop = true   # show the share menu (this run only)
	GameManager.commessa = run
	var briefing: CommessaBriefing = BRIEFING.instantiate()
	briefing.change_scene_on_choice = false
	_show(briefing)


func _show(node: Node) -> void:
	if _screen:
		_screen.queue_free()
	_screen = node
	add_child(node)


func _level(phase: int) -> CommessaLevel:
	run.phase = phase
	var level: CommessaLevel = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	_show(level)
	return level


func _physics_process(_delta: float) -> void:
	_frame += 1
	match _frame:
		90:
			(_screen as CommessaBriefing).choice.choose()
			_level(0)
		150, 210, 270, 330:
			var level := _screen as CommessaLevel
			var p := level.player
			p.global_position = Vector2(24 * 16 * ((_frame - 90) / 60) + 120, 12 * 16)
			p.get_node("Camera").reset_smoothing()
		400:
			var level := _screen as CommessaLevel
			level.complete()
			level.hud.hide_tally()
			level._after_tally()
		480:
			(_screen as CommessaLevel).module_select.choose()
			get_tree().paused = false
			_level(2)
		560:
			var level := _screen as CommessaLevel
			level.player.global_position = Vector2(level.arena_rect.position.x + 60, 12 * 16)
			level.player.get_node("Camera").reset_smoothing()
		700:
			var level := _screen as CommessaLevel
			GameManager.add_score(12345)
			level.complete()
			level.hud.hide_tally()
			level._after_tally()
