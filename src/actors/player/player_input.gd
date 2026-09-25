class_name PlayerInput
extends RefCounted
## Snapshot of the player's intent for one physics frame. Filled from devices
## by default; tests and the attract-mode demo can drive it directly.

var move: Vector2 = Vector2.ZERO
var jump_pressed: bool = false
var jump_held: bool = false
var attack_pressed: bool = false
## Held attack charges the swing (see the Charge state).
var attack_held: bool = false
var dash_pressed: bool = false
var special_pressed: bool = false


func read_from_devices() -> void:
	move = Vector2(
		Input.get_axis(&"move_left", &"move_right"),
		Input.get_axis(&"move_up", &"move_down"))
	jump_pressed = Input.is_action_just_pressed(&"jump")
	jump_held = Input.is_action_pressed(&"jump")
	attack_pressed = Input.is_action_just_pressed(&"attack")
	attack_held = Input.is_action_pressed(&"attack")
	dash_pressed = InputMap.has_action(&"dash") and Input.is_action_just_pressed(&"dash")
	special_pressed = Input.is_action_just_pressed(&"special")


## Clears one-shot presses (after they have been consumed for this frame).
func clear_presses() -> void:
	jump_pressed = false
	attack_pressed = false
	special_pressed = false
	dash_pressed = false


func wants_up() -> bool:
	return move.y < -0.5


func wants_down() -> bool:
	return move.y > 0.5
