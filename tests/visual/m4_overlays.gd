extends Node
## Visual check for M4 overlays in level 1: pause menu (~f60), options (~f120),
## Radicle Store (~f200), CONTINUE (~f290).
## godot --path . res://tests/visual/m4_overlays.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 330

const LEVEL := preload("res://src/level/level_1/level_1.tscn")

var level: Level
var _frame: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	GameManager.reset_run()
	GameManager.add_budget(260)
	level = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child(level)
	level.player.use_device_input = false


func _process(_delta: float) -> void:
	_frame += 1
	match _frame:
		30:
			level.hud.open_pause_menu()
		90:
			level.hud.pause_menu().index = 1
			level.hud._on_pause_chosen(1)
		150:
			level.hud._options.visible = false
			level.hud.close_pause_menu()
			var store: Store = level.entities.get_children().filter(func(n: Node) -> bool: return n is Store)[0]
			level.player.global_position = store.global_position + Vector2(0, -1)
			level.player.get_node("Camera").reset_smoothing()
		170:
			var store: Store = level.entities.get_children().filter(func(n: Node) -> bool: return n is Store)[0]
			var ui := store.open()
			ui.menu().index = 2
			ui.menu().refresh()
			ui._update_details()
		240:
			for n in get_tree().root.get_children():
				if n is StoreUI:
					(n as StoreUI).close()
			level.hud.show_continue()
