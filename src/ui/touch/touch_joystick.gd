class_name TouchJoystick
extends Node2D
## Floating stick for phones: the first touch in the left part of the screen sets the
## center, dragging gives the direction (8 ways: walk, ladders, crouch, diagonals). It
## presses the same actions as the keyboard (move_left...), so gameplay is unchanged.
## Play-tested: four separate arrow buttons were the hardest part on a phone.

## Touches starting left of this x (and below the HUD) belong to the stick.
const ZONE := Rect2(0, 56, 176, 168)
const RADIUS := 18.0
const DEAD_ZONE := 5.0
## A direction counts when its share of the drag is above this (cos 67.5°): 8 ways.
const AXIS_SHARE := 0.38
## Faint resting ring that shows where the stick is.
const HINT_AT := Vector2(40, 194)

const ACTIONS := {&"move_left": Vector2.LEFT, &"move_right": Vector2.RIGHT,
	&"move_up": Vector2.UP, &"move_down": Vector2.DOWN}

var _index: int = -1
var _origin: Vector2 = Vector2.ZERO
var _vector: Vector2 = Vector2.ZERO
var _held: Dictionary[StringName, bool] = {}


func _input(event: InputEvent) -> void:
	if not is_visible_in_tree():
		return
	var touch := event as InputEventScreenTouch
	var drag := event as InputEventScreenDrag
	if touch and touch.pressed and _index == -1 and ZONE.has_point(touch.position):
		_index = touch.index
		_origin = touch.position
		_vector = Vector2.ZERO
	elif touch and not touch.pressed and touch.index == _index:
		_index = -1
		_vector = Vector2.ZERO
	elif drag and drag.index == _index:
		_vector = (drag.position - _origin).limit_length(RADIUS)
	else:
		return
	_apply()
	queue_redraw()
	get_viewport().set_input_as_handled()


## Current direction (each axis -1, 0 or 1).
func direction() -> Vector2:
	if _vector.length() < DEAD_ZONE:
		return Vector2.ZERO
	var n := _vector.normalized()
	return Vector2(signf(n.x) if absf(n.x) > AXIS_SHARE else 0.0, signf(n.y) if absf(n.y) > AXIS_SHARE else 0.0)


func _apply() -> void:
	var dir := direction()
	for action: StringName in ACTIONS:
		var axis: Vector2 = ACTIONS[action]
		var want := dir.dot(axis) > 0.5
		if want and not _held.get(action, false):
			Input.action_press(action)
			_held[action] = true
		elif not want and _held.get(action, false):
			Input.action_release(action)
			_held[action] = false


func release_all() -> void:
	_index = -1
	_vector = Vector2.ZERO
	_apply()
	queue_redraw()


func _exit_tree() -> void:
	release_all()


func _draw() -> void:
	var center := _origin if _index != -1 else HINT_AT
	var alpha := 0.35 if _index != -1 else 0.15
	draw_arc(center, RADIUS, 0.0, TAU, 32, Color(1, 1, 1, alpha), 1.0)
	draw_circle(center + _vector, 8.0, Color(1, 1, 1, alpha + 0.15))
