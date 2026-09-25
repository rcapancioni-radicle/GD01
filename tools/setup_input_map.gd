extends SceneTree
## Writes the input map into project.godot (keyboard + gamepad).
## Run: godot --headless --path . -s tools/setup_input_map.gd

const DEADZONE := 0.25

# action -> { keys: [Key...], buttons: [JoyButton...], axes: [[JoyAxis, direction]...] }
var actions := {
	"move_left":  {"keys": [KEY_LEFT, KEY_A], "buttons": [JOY_BUTTON_DPAD_LEFT], "axes": [[JOY_AXIS_LEFT_X, -1.0]]},
	"move_right": {"keys": [KEY_RIGHT, KEY_D], "buttons": [JOY_BUTTON_DPAD_RIGHT], "axes": [[JOY_AXIS_LEFT_X, 1.0]]},
	"move_up":    {"keys": [KEY_UP, KEY_W], "buttons": [JOY_BUTTON_DPAD_UP], "axes": [[JOY_AXIS_LEFT_Y, -1.0]]},
	"move_down":  {"keys": [KEY_DOWN, KEY_S], "buttons": [JOY_BUTTON_DPAD_DOWN], "axes": [[JOY_AXIS_LEFT_Y, 1.0]]},
	"jump":       {"keys": [KEY_Z, KEY_SPACE], "buttons": [JOY_BUTTON_A], "axes": []},
	"attack":     {"keys": [KEY_X, KEY_J], "buttons": [JOY_BUTTON_X], "axes": []},
	"special":    {"keys": [KEY_C, KEY_K], "buttons": [JOY_BUTTON_Y], "axes": []},
	"dash":       {"keys": [KEY_SHIFT, KEY_L], "buttons": [JOY_BUTTON_B], "axes": []},
	"start":      {"keys": [KEY_ENTER, KEY_1], "buttons": [JOY_BUTTON_START], "axes": []},
	"insert_coin": {"keys": [KEY_5], "buttons": [JOY_BUTTON_BACK], "axes": []},
	"pause":      {"keys": [KEY_ESCAPE, KEY_P], "buttons": [JOY_BUTTON_START], "axes": []},
}


func _init() -> void:
	for action: String in actions:
		var spec: Dictionary = actions[action]
		var events: Array[InputEvent] = []
		for key: Key in spec["keys"]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			events.append(ev)
		for button: JoyButton in spec["buttons"]:
			var ev := InputEventJoypadButton.new()
			ev.button_index = button
			events.append(ev)
		for axis: Array in spec["axes"]:
			var ev := InputEventJoypadMotion.new()
			ev.axis = axis[0]
			ev.axis_value = axis[1]
			events.append(ev)
		ProjectSettings.set_setting("input/" + action, {"deadzone": DEADZONE, "events": events})
	var err := ProjectSettings.save()
	print("Input map written (%d actions), result: %s" % [actions.size(), error_string(err)])
	quit(0 if err == OK else 1)
