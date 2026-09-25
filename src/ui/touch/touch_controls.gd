class_name TouchControls
extends CanvasLayer
## On-screen controls for phones and touchscreens: a d-pad on the left, jump /
## attack / SELECT on the right, pause at the top. They are TouchScreenButtons
## bound to the same input actions as the keyboard, so gameplay code is unchanged.
## Shown according to the "touch_controls" setting: auto (only on touch devices), on, off.

const DIR := "res://assets/ui/touch/"
## [name, action, center, touch radius, passby (slide between buttons)]
const LAYOUT: Array = [
	["left", &"move_left", Vector2(22, 186), 16.0, true],
	["right", &"move_right", Vector2(66, 186), 16.0, true],
	["up", &"move_up", Vector2(44, 164), 16.0, true],
	["down", &"move_down", Vector2(44, 208), 16.0, true],
	["jump", &"jump", Vector2(354, 192), 20.0, false],
	["attack", &"attack", Vector2(314, 202), 20.0, false],
	["special", &"special", Vector2(326, 164), 15.0, false],
	["pause", &"pause", Vector2(364, 50), 12.0, false],
]

var buttons: Dictionary[StringName, TouchScreenButton] = {}


func _init() -> void:
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	add_to_group(&"touch_controls")
	for spec: Array in LAYOUT:
		var button := TouchScreenButton.new()
		button.texture_normal = load(DIR + spec[0] + "_normal.png")
		button.texture_pressed = load(DIR + spec[0] + "_pressed.png")
		button.action = spec[1]
		button.passby_press = spec[4]
		var shape := CircleShape2D.new()
		shape.radius = spec[3]
		button.shape = shape
		button.shape_centered = true
		var size: Vector2 = button.texture_normal.get_size()
		button.position = spec[2] - size * 0.5
		add_child(button)
		buttons[spec[1]] = button
	refresh()


## Applies the setting (auto: only when the device has a touchscreen).
func refresh() -> void:
	visible = should_show()


static func should_show() -> bool:
	match String(SaveManager.get_setting("touch_controls", "auto")):
		"on":
			return true
		"off":
			return false
	return DisplayServer.is_touchscreen_available()
