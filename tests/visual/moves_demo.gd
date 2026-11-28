extends Node
## Visual check for the combat depth: dash, charged swing on the Micromanager's weak
## spot, a parry ("obiezione gestita"). Prints the frames of the key moments.
## godot --path . res://tests/visual/moves_demo.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 600

const SANDBOX := preload("res://src/level/sandbox/sandbox.tscn")
const R := Vector2.RIGHT

var level: Level
var _frame: int = 0


func steps() -> Array[Dictionary]:
	var s: Array[Dictionary] = [
		{"t": 0.3},
		{"t": 0.35, "dash": true},                 # dash toward the Micromanager
		{"t": 0.4, "move": R},
		{"t": 0.9, "attack": true, "hold": true},  # swing, then charge...
		{"t": 0.5},                                # ...release: charged swing
	]
	for i in 9:                                    # timed swings (a pause before each): parry his grab
		s.append({"t": 0.45, "attack": true})
	s.append({"t": 1.0})
	return s


func _ready() -> void:
	level = SANDBOX.instantiate()
	add_child(level)
	level.player.parried.connect(_on_parried)
	var timeline := InputTimeline.new()
	add_child(timeline)
	timeline.start(level.player, steps())


func _physics_process(_delta: float) -> void:
	_frame += 1
	var state := level.player.state_machine.current_state_name()
	if state == &"Dash" or state == &"Charge":
		print("%d %s" % [_frame, state])


func _on_parried(_hitbox: Hitbox) -> void:
	print("%d PARRY" % _frame)
