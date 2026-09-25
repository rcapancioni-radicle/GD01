extends Node
## Visual check for M2: scripted fight through the sandbox (managers, drops, juice).
## godot --path . res://tests/visual/combat_demo.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 1200

const SANDBOX := preload("res://src/level/sandbox/sandbox.tscn")
const R := Vector2.RIGHT
const L := Vector2.LEFT
const U := Vector2.UP
const D := Vector2.DOWN

## Print a trace line every N physics frames (0 = off). Used to tune the steps.
@export var trace_every: int = 0

var level: Level
var _frame: int = 0


func steps() -> Array[Dictionary]:
	var s: Array[Dictionary] = []
	# Act 1: the Micromanager comes over while the client swings at the dummy.
	s.append_array([{"t": 0.3}, {"t": 0.5, "move": R}])
	for i in 9:
		s.append({"t": 0.3, "attack": true})
	s.append({"t": 1.2, "move": R})             # collect the dropped budget
	# Act 2: ladder, dummy and the record on the high platform.
	s.append_array([
		{"t": 0.85, "move": R},
		{"t": 2.6, "move": U},
		{"t": 0.35, "move": R},
		{"t": 0.3, "attack": true},
		{"t": 0.3, "attack": true},
		{"t": 0.7, "move": R},
	])
	# Act 3: the Manager in Call. Crouch under the first swoop, hit the second.
	s.append({"t": 0.5, "call": _teleport.bind(Vector2(372, 224))})
	s.append({"t": 1.6, "move": D})
	s.append({"t": 1.6})
	for i in 4:
		s.append({"t": 0.3, "attack": true})
	# Act 4: the Excel Keeper on the step. Crouch under the fan, climb up, hit.
	s.append({"t": 0.4, "call": _teleport.bind(Vector2(548, 224))})
	s.append({"t": 1.2, "move": D})
	s.append({"t": 0.45, "move": R, "jump": true})
	s.append({"t": 0.25, "move": R})
	for i in 5:
		s.append({"t": 0.3, "attack": true})
	s.append({"t": 1.5})
	return s


func _teleport(to: Vector2) -> void:
	level.player.global_position = to
	level.player.velocity = Vector2.ZERO
	level.player.get_node("Camera").reset_smoothing()


func _ready() -> void:
	level = SANDBOX.instantiate()
	add_child(level)
	var timeline := InputTimeline.new()
	add_child(timeline)
	timeline.start(level.player, steps())


func _physics_process(_delta: float) -> void:
	_frame += 1
	if trace_every <= 0 or _frame % trace_every != 0:
		return
	var p := level.player
	var line := "%4d P x=%5.0f y=%5.0f %-6s hp=%d | score=%d budget=%d rec=%d%%" % [_frame, p.global_position.x,
			p.global_position.y, p.state_machine.current_state_name(), p.health.current, GameManager.score,
			GameManager.budget, GameManager.records_percent()]
	for e in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := e as Enemy
		line += " | %s x=%.0f y=%.0f %s hp=%d" % [enemy.data.id, enemy.global_position.x, enemy.global_position.y,
				enemy.state_machine.current_state_name(), enemy.health.current]
	print(line)
