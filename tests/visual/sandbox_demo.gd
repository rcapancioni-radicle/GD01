extends Node
## Visual check for M1: plays a scripted run through the sandbox.
## godot --path . res://tests/visual/sandbox_demo.tscn --write-movie /tmp/gd01/f.png --fixed-fps 60 --quit-after 900

const SANDBOX := preload("res://src/level/sandbox/sandbox.tscn")
const R := Vector2.RIGHT
const L := Vector2.LEFT
const U := Vector2.UP
const D := Vector2.DOWN


func _ready() -> void:
	var level: Level = SANDBOX.instantiate()
	add_child(level)
	var timeline := InputTimeline.new()
	add_child(timeline)
	var steps: Array[Dictionary] = [
		{"t": 0.4},
		{"t": 1.15, "move": R},                 # walk to the first dummy
		{"t": 0.35, "attack": true},
		{"t": 0.35, "attack": true},
		{"t": 0.35, "attack": true},
		{"t": 0.5, "move": D},                  # crouch
		{"t": 0.3, "move": D, "attack": true},  # low swing
		{"t": 0.25, "move": L, "jump": true},   # hop back...
		{"t": 0.6, "move": R, "jump": true},    # ...and a full jump forward
		{"t": 1.2, "move": R},                  # to the ladder
		{"t": 2.6, "move": U},                  # climb to the high platform
		{"t": 0.35, "move": R},
		{"t": 0.35, "attack": true},            # dummy on the platform
		{"t": 0.35, "attack": true},
		{"t": 1.1, "move": R},                  # walk off the edge, into the cables
		{"t": 0.6},
		{"t": 0.8, "move": R},                  # into the pit: death and respawn
		{"t": 2.5},
	]
	timeline.start(level.player, steps)
