class_name TouchControls
extends CanvasLayer
## On-screen controls for phones and touchscreens: a floating stick on the left
## (TouchJoystick), big attack / jump and smaller dash / SELECT on the right, low on
## the floor band so the thumbs cover as little action as possible; pause at the top.
## They press the same input actions as the keyboard, so gameplay code is unchanged.
## Shown according to the "touch_controls" setting: auto (only on touch devices), on, off.
##
## Play-tested on phones ("I have to tap jump several times"), so the buttons are
## forgiving:
## - a touch anywhere in the lower right, also on the black bars beside the picture
##   (phones are wider than the game), goes to the nearest button: no dead spots;
## - a quick tap is never lost: the press lasts at least one full physics step;
## - the thumb can slide between attack and jump without lifting.

const DIR := "res://assets/ui/touch/"
## [name, action, center, radius (drawing and nearest-button weight)]
const LAYOUT: Array = [
	["attack", &"attack", Vector2(322, 202), 22.0],
	["jump", &"jump", Vector2(362, 182), 22.0],
	["dash", &"dash", Vector2(294, 174), 16.0],
	["special", &"special", Vector2(334, 150), 14.0],
	["pause", &"pause", Vector2(364, 50), 12.0],
]
## Touches right of this x and below this y belong to the action buttons (the
## nearest one wins), even outside the game picture.
const ACTION_ZONE_X := 236.0
const ACTION_ZONE_Y := 120.0
## Outside the zone a touch still counts within this many radii of a button.
const REACH := 1.8
## Buttons the thumb can slide between.
const SLIDE: Array[StringName] = [&"attack", &"jump", &"dash", &"special"]

var buttons: Dictionary[StringName, TouchButton] = {}
var joystick: TouchJoystick

## Touch index -> action held by that finger.
var _fingers: Dictionary[int, StringName] = {}
## Action -> physics frame of its press; releases wait for the next physics step.
var _pressed_at: Dictionary[StringName, int] = {}
var _pending_release: Array[StringName] = []


func _init() -> void:
	layer = 15
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	add_to_group(&"touch_controls")
	for spec: Array in LAYOUT:
		var button := TouchButton.new()
		button.setup(load(DIR + spec[0] + "_normal.png"), load(DIR + spec[0] + "_pressed.png"), spec[1], spec[2], spec[3])
		add_child(button)
		buttons[spec[1]] = button
	joystick = TouchJoystick.new()
	joystick.standalone = false
	add_child(joystick)
	refresh()


## Applies the setting (auto: only when the device has a touchscreen).
func refresh() -> void:
	visible = should_show()
	if not visible:
		release_all()


static func should_show() -> bool:
	match String(SaveManager.get_setting("touch_controls", "auto")):
		"on":
			return true
		"off":
			return false
	return DisplayServer.is_touchscreen_available()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if joystick.handle(event):
		get_viewport().set_input_as_handled()
		return
	var touch := event as InputEventScreenTouch
	var drag := event as InputEventScreenDrag
	if touch and touch.pressed:
		var action := button_at(touch.position)
		if action != &"":
			_fingers[touch.index] = action
			_press(action)
			get_viewport().set_input_as_handled()
	elif touch and _fingers.has(touch.index):
		_release(_fingers[touch.index])
		_fingers.erase(touch.index)
		get_viewport().set_input_as_handled()
	elif drag and _fingers.has(drag.index):
		var held := _fingers[drag.index]
		var over := button_at(drag.position)
		if held in SLIDE and over in SLIDE and over != held:
			_release(held)
			_fingers[drag.index] = over
			_press(over)
		get_viewport().set_input_as_handled()


## The action of the button a touch at `at` (viewport coordinates, also outside
## the picture) goes to; empty when the touch is not for the buttons.
func button_at(at: Vector2) -> StringName:
	var best := &""
	var best_score := INF
	var in_zone := at.x >= ACTION_ZONE_X and at.y >= ACTION_ZONE_Y
	for action: StringName in buttons:
		var b := buttons[action]
		var score := at.distance_to(b.center) / b.radius
		var allowed := score <= REACH or (in_zone and action in SLIDE)
		if allowed and score < best_score:
			best = action
			best_score = score
	return best


func _press(action: StringName) -> void:
	_pending_release.erase(action)
	if _held_by_fingers(action) > 1:
		return   # already down (two fingers on one button)
	_pressed_at[action] = Engine.get_physics_frames()
	_send(action, true)
	buttons[action].set_pressed(true)


func _release(action: StringName) -> void:
	if _held_by_fingers(action) > 1:
		return
	if not action in _pending_release:
		_pending_release.append(action)


func _physics_process(_delta: float) -> void:
	# A tap shorter than a physics step would never be seen as "just pressed": hold
	# every press until a physics step has run with it down.
	var now := Engine.get_physics_frames()
	for action in _pending_release.duplicate():
		if now > int(_pressed_at.get(action, -10)) + 1:
			_pending_release.erase(action)
			_send(action, false)
			buttons[action].set_pressed(false)


func _held_by_fingers(action: StringName) -> int:
	return _fingers.values().count(action)


## The same event a key would send: actions and their listeners (pause, menus) react.
func _send(action: StringName, pressed: bool) -> void:
	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	event.strength = 1.0 if pressed else 0.0
	Input.parse_input_event(event)


func release_all() -> void:
	for action: StringName in _pressed_at:
		if Input.is_action_pressed(action):
			_send(action, false)
		buttons[action].set_pressed(false)
	_pressed_at.clear()
	_fingers.clear()
	_pending_release.clear()
	if joystick:
		joystick.release_all()


## Makes the button of `action` pulse (the first-steps hints on a phone); empty: none.
func set_hint(action: StringName) -> void:
	for a: StringName in buttons:
		buttons[a].hinted = a == action


func _exit_tree() -> void:
	release_all()
