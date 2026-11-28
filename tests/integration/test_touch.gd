extends GutTest
## Touch support: on-screen buttons fire the gameplay actions, menus react to taps.

var _saved_setting: Variant


func before_each() -> void:
	_saved_setting = SaveManager.get_setting("touch_controls", "auto")


func after_each() -> void:
	SaveManager.set_setting("touch_controls", _saved_setting)
	for action in [&"jump", &"attack"]:
		Input.action_release(action)


func _touch(at: Vector2, pressed: bool) -> void:
	var event := InputEventScreenTouch.new()
	event.index = 0
	event.position = at
	event.pressed = pressed
	Input.parse_input_event(event)


func test_setting_decides_visibility() -> void:
	var controls: TouchControls = add_child_autofree(TouchControls.new())
	SaveManager.set_setting("touch_controls", "on")
	controls.refresh()
	assert_true(controls.visible)
	SaveManager.set_setting("touch_controls", "off")
	controls.refresh()
	assert_false(controls.visible)


func test_jump_button_fires_the_jump_action() -> void:
	SaveManager.set_setting("touch_controls", "on")
	var controls: TouchControls = add_child_autofree(TouchControls.new())
	await wait_frames(2)
	var center := controls.buttons[&"jump"].center
	_touch(center, true)
	await wait_frames(2)
	assert_true(Input.is_action_pressed(&"jump"), "touching the button presses jump")
	_touch(center, false)
	await wait_physics_frames(3)
	assert_false(Input.is_action_pressed(&"jump"), "and releasing it releases jump")


func test_forgiving_buttons() -> void:
	var controls: TouchControls = add_child_autofree(TouchControls.new())
	assert_eq(controls.button_at(Vector2(410, 186)), &"jump", "on the black bar right of the picture")
	assert_eq(controls.button_at(Vector2(330, 236)), &"attack", "below the picture")
	assert_eq(controls.button_at(Vector2(250, 130)), &"dash", "anywhere in the lower right: the nearest")
	assert_eq(controls.button_at(Vector2(200, 60)), &"", "not in the middle of the screen")
	assert_eq(controls.button_at(Vector2(366, 52)), &"pause")
	assert_true(TouchJoystick.in_zone(Vector2(-30, 200)), "the stick works on the left bar too")


func test_a_quick_tap_still_jumps() -> void:
	SaveManager.set_setting("touch_controls", "on")
	var controls: TouchControls = add_child_autofree(TouchControls.new())
	await wait_physics_frames(1)
	var center := controls.buttons[&"jump"].center
	_touch(center, true)
	_touch(center, false)                 # press and release in the same frame
	await wait_frames(1)
	assert_true(Input.is_action_pressed(&"jump"), "held until a physics step has seen it")
	await wait_physics_frames(3)
	assert_false(Input.is_action_pressed(&"jump"), "then released")


func test_sliding_the_thumb_from_attack_to_jump() -> void:
	SaveManager.set_setting("touch_controls", "on")
	var controls: TouchControls = add_child_autofree(TouchControls.new())
	await wait_physics_frames(1)
	_touch(controls.buttons[&"attack"].center, true)
	await wait_physics_frames(2)
	_drag(controls.buttons[&"jump"].center)
	await wait_physics_frames(3)
	assert_true(Input.is_action_pressed(&"jump"))
	assert_false(Input.is_action_pressed(&"attack"))
	_touch(controls.buttons[&"jump"].center, false)
	await wait_physics_frames(3)


func test_every_action_has_a_control() -> void:
	var controls: TouchControls = add_child_autofree(TouchControls.new())
	for action in [&"jump", &"attack", &"dash", &"special", &"pause"]:
		assert_true(controls.buttons.has(action), "button for %s" % action)
	assert_not_null(controls.joystick, "a stick for the four directions")


func _drag(at: Vector2) -> void:
	var event := InputEventScreenDrag.new()
	event.index = 0
	event.position = at
	Input.parse_input_event(event)


func test_floating_stick_moves_and_climbs() -> void:
	SaveManager.set_setting("touch_controls", "on")
	var controls: TouchControls = add_child_autofree(TouchControls.new())
	await wait_frames(2)
	var start := Vector2(60, 180)                     # anywhere in the left part
	_touch(start, true)
	_drag(start + Vector2(14, 1))
	await wait_frames(2)
	assert_true(Input.is_action_pressed(&"move_right"), "drag right: walk right")
	assert_false(Input.is_action_pressed(&"move_up"))
	_drag(start + Vector2(1, -14))
	await wait_frames(2)
	assert_true(Input.is_action_pressed(&"move_up"), "drag up: climb")
	assert_false(Input.is_action_pressed(&"move_right"))
	_drag(start + Vector2(10, 10))
	await wait_frames(2)
	assert_true(Input.is_action_pressed(&"move_right") and Input.is_action_pressed(&"move_down"), "diagonals")
	_touch(start + Vector2(10, 10), false)
	await wait_frames(2)
	for action in [&"move_left", &"move_right", &"move_up", &"move_down"]:
		assert_false(Input.is_action_pressed(action), "released with the thumb")
	controls.queue_free()


func test_tapping_a_menu_row_chooses_it() -> void:
	var menu: MenuList = add_child_autofree(MenuList.new())
	menu.sounds = false
	var picked: Array[int] = []
	menu.chosen.connect(func(i: int) -> void: picked.append(i))
	menu.set_rows([func() -> String: return "A", func() -> String: return "B"] as Array[Callable])
	menu.tap(1)
	assert_eq(picked, [1] as Array[int])


func test_tapping_the_sides_of_a_value_row_adjusts_it() -> void:
	var menu: MenuList = add_child_autofree(MenuList.new())
	menu.sounds = false
	menu.adjustable_rows = [0]
	var steps: Array[int] = []
	menu.adjusted.connect(func(_row: int, direction: int) -> void: steps.append(direction))
	menu.set_rows([func() -> String: return "MUSICA < 8 >"] as Array[Callable])
	menu.tap(0, 0.1)
	menu.tap(0, 0.9)
	assert_eq(steps, [-1, 1] as Array[int])


func test_options_cycle_the_touch_setting() -> void:
	var options: OptionsPanel = add_child_autofree(OptionsPanel.new())
	var path := SaveManager.save_path
	SaveManager.save_path = "user://test_touch_save.json"
	SaveManager.set_setting("touch_controls", "auto")
	options.menu().sounds = false
	options.menu().tap(4, 0.9)
	assert_eq(SaveManager.get_setting("touch_controls"), "on")
	options.menu().tap(4, 0.9)
	assert_eq(SaveManager.get_setting("touch_controls"), "off")
	SaveManager.save_path = path
