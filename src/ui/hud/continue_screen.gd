class_name ContinueScreen
extends PanelContainer
## Coin-op "CONTINUE? 9..0" on the last life. Pauses the game until the
## player continues (credit or free play) or the countdown runs out.

signal chosen
signal expired

const SECONDS := 9

var seconds_left: int = 0

var _count: Label
var _prompt: Label
var _timer: Timer


func _ready() -> void:
	add_theme_stylebox_override(&"panel", UiKit.panel_style())
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	position = Vector2(112, 56)
	custom_minimum_size = Vector2(160, 96)
	visible = false
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override(&"separation", 8)
	add_child(box)
	var title := Label.new()
	title.text = tr("CONTINUE_TITLE")
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(title)
	_count = Label.new()
	_count.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_count.add_theme_font_size_override(&"font_size", 32)
	_count.add_theme_color_override(&"font_color", Palette.RADICLE_RED)
	box.add_child(_count)
	_prompt = Label.new()
	_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(_prompt)
	_timer = Timer.new()
	_timer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_timer)
	_timer.timeout.connect(tick)


func start() -> void:
	get_tree().paused = true
	seconds_left = SECONDS
	visible = true
	_refresh()
	_timer.start(1.0)


## One second of the countdown (driven by the timer; exposed for tests).
func tick() -> void:
	seconds_left -= 1
	if seconds_left < 0:
		_hide()
		expired.emit()
		return
	AudioManager.sfx(&"deadline_tick")
	_refresh()


## Accepts the continue if allowed (credit or free play).
func try_continue() -> bool:
	if not visible or not GameManager.can_start():
		AudioManager.sfx(&"denied")
		return false
	if not GameManager.config.free_play:
		GameManager.credits -= 1
		EventBus.credits_changed.emit(GameManager.credits)
	_hide()
	AudioManager.sfx(&"menu_confirm")
	chosen.emit()
	return true


## Handles START / INSERT COIN. Returns true if the event was used.
func handle(event: InputEvent) -> bool:
	if event.is_action_pressed(&"insert_coin"):
		GameManager.insert_coin()
		AudioManager.sfx(&"coin_insert")
		_refresh()
	elif event.is_action_pressed(&"start") or event.is_action_pressed(&"ui_accept") \
			or (event is InputEventMouseButton and event.pressed):
		try_continue()
	else:
		return false
	return true


func _refresh() -> void:
	_count.text = str(seconds_left)
	_prompt.text = tr("TITLE_PRESS_START") if GameManager.can_start() else tr("TITLE_INSERT_COIN")


func _hide() -> void:
	_timer.stop()
	visible = false
	get_tree().paused = false
