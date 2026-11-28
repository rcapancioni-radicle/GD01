class_name TouchButton
extends Sprite2D
## A round on-screen button (drawing only): TouchControls decides which button a
## touch goes to and presses its action.

var action: StringName = &""
var center: Vector2 = Vector2.ZERO
var radius: float = 16.0
var texture_normal: Texture2D
var texture_pressed: Texture2D
var pressed: bool = false
## Pulses to say "press me" (first-steps hints).
var hinted: bool = false:
	set(value):
		hinted = value
		if not value:
			scale = Vector2.ONE
			modulate = Color.WHITE

var _t: float = 0.0


func _process(delta: float) -> void:
	if not hinted:
		return
	_t += delta
	var k := 0.5 + 0.5 * sin(_t * 8.0)
	scale = Vector2.ONE * (1.0 + 0.15 * k)
	modulate = Color(1.0, 0.86 + 0.14 * (1.0 - k), 0.3 + 0.7 * (1.0 - k))


func setup(normal: Texture2D, pressed_texture: Texture2D, action_: StringName, center_: Vector2, radius_: float) -> void:
	texture_normal = normal
	texture_pressed = pressed_texture
	texture = normal
	action = action_
	center = center_
	radius = radius_
	position = center_
	name = String(action_).capitalize()


func set_pressed(on: bool) -> void:
	pressed = on
	texture = texture_pressed if on else texture_normal
