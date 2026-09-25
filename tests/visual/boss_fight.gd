extends Node
## Visual check for M5: the client (invulnerable) stands in an arena and swings
## now and then while the boss cycles through his attacks. Prints state changes.
## godot --path . res://tests/visual/boss_fight.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 1800
## Set `branch` to &"roberto" for the executive floor (or pass -- roberto on the command line).

@export var branch: StringName = &"angelo"

var level: Level
var _frame: int = 0
var _last: StringName = &""


func _ready() -> void:
	if "roberto" in OS.get_cmdline_user_args():
		branch = &"roberto"
	GameManager.reset_run()
	GameManager.add_budget(200)
	level = load(Scenes.BRANCHES[branch]).instantiate()
	level.end_of_level_side_effects = false
	add_child(level)
	level.player.health.invulnerable = true
	level.player.use_device_input = false


func _physics_process(_delta: float) -> void:
	_frame += 1
	if _frame == 10:
		level.player.global_position = Vector2(level.arena_rect.position.x + 80.0, level.arena_rect.end.y - 1.0)
		level.player.get_node("Camera").reset_smoothing()
	# Simple sparring partner: walk up to the boss, then swing.
	if _frame > 150 and is_instance_valid(level.boss) and level.boss.active:
		var dx := level.boss.global_position.x - level.player.global_position.x
		level.player.input.move = Vector2(signf(dx), 0) if absf(dx) > 56.0 else Vector2.ZERO
		if absf(dx) <= 90.0 and _frame % 24 == 0:
			level.player.input.attack_pressed = true
	var state := level.boss.state_machine.current_state_name() if is_instance_valid(level.boss) else &"-"
	if state != _last:
		_last = state
		print("frame %4d  %s  hp=%d phase=%d" % [_frame, state, level.boss.health.current, level.boss.phase])
