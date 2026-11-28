extends Node
## Visual check of the end of a boss: the partner concedes, the victory sting, the
## banner and the arrows to the elevator (also the edge arrow when it is off screen).
## godot --path . res://tests/visual/boss_defeat.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 420

const LEVEL := preload("res://src/level/sales/sales.tscn")

var level: Level
var _frame: int = 0


func _ready() -> void:
	GameManager.reset_run()
	level = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child(level)
	await get_tree().physics_frame
	level.player.health.invulnerable = true
	level.player.use_device_input = false
	level.player.input = PlayerInput.new()
	level.player.global_position = Vector2(level.arena_rect.position.x + 64.0, level.arena_rect.end.y - 1.0)


func _physics_process(_delta: float) -> void:
	_frame += 1
	if _frame == 120 and level.boss:
		level.boss.health.kill()
