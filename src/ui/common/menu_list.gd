class_name MenuList
extends VBoxContainer
## Keyboard/gamepad vertical menu with a "> " cursor. Rows are callables that
## return their text (so values like "MUSICA < 8 >" refresh on their own).
## Only the active list reacts to input: nested menus deactivate their parent.

signal chosen(index: int)
signal adjusted(index: int, direction: int)
signal moved(index: int)
signal cancelled

const SELECTED := Palette.GOLD
const NORMAL := Color.WHITE

@export var active: bool = true
@export var sounds: bool = true
## Rows with a value (< x >): a tap on their left or right half adjusts them.
var adjustable_rows: Array[int] = []

var index: int = 0
var _rows: Array[Callable] = []
var _enabled: Array[bool] = []


func set_rows(rows: Array[Callable]) -> void:
	for child in get_children():
		child.queue_free()
	_rows = rows
	_enabled.clear()
	for i in rows.size():
		_enabled.append(true)
		var label := Label.new()
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		label.gui_input.connect(_on_row_input.bind(i, label))
		add_child(label)
	index = clampi(index, 0, maxi(rows.size() - 1, 0))
	refresh()


func set_row_enabled(row: int, enabled: bool) -> void:
	_enabled[row] = enabled
	refresh()


func refresh() -> void:
	var labels := get_children().filter(func(n: Node) -> bool: return not n.is_queued_for_deletion())
	for i in mini(labels.size(), _rows.size()):
		var label := labels[i] as Label
		label.text = ("> " if i == index else "  ") + String(_rows[i].call())
		label.modulate = SELECTED if i == index else NORMAL
		label.modulate.a = 1.0 if _enabled[i] else 0.45


func move(step: int) -> void:
	if _rows.is_empty():
		return
	index = wrapi(index + step, 0, _rows.size())
	_play(&"menu_move")
	refresh()
	moved.emit(index)


## Handles one input event (exposed so tests and parents can feed events).
func handle(event: InputEvent) -> bool:
	if not active or not is_visible_in_tree() or _rows.is_empty():
		return false
	if event.is_action_pressed(&"ui_up", true):
		move(-1)
	elif event.is_action_pressed(&"ui_down", true):
		move(1)
	elif event.is_action_pressed(&"ui_left", true):
		adjusted.emit(index, -1)
		_play(&"menu_move")
		refresh()
	elif event.is_action_pressed(&"ui_right", true):
		adjusted.emit(index, 1)
		_play(&"menu_move")
		refresh()
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"start"):
		if _enabled[index]:
			_play(&"menu_confirm")
			chosen.emit(index)
		else:
			_play(&"denied")
	elif event.is_action_pressed(&"ui_cancel"):
		_play(&"menu_back")
		cancelled.emit()
	else:
		return false
	return true


## Touch / mouse: a tap selects and confirms a row (or adjusts a value row).
func tap(row: int, x_ratio: float = 0.5) -> void:
	if not active or row >= _rows.size():
		return
	index = row
	refresh()
	moved.emit(index)
	if row in adjustable_rows and (x_ratio < 0.4 or x_ratio > 0.6):
		adjusted.emit(row, -1 if x_ratio < 0.4 else 1)
		_play(&"menu_move")
		refresh()
	elif _enabled[row]:
		_play(&"menu_confirm")
		chosen.emit(row)
	else:
		_play(&"denied")


func _on_row_input(event: InputEvent, row: int, label: Label) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		tap(row, (event as InputEventMouseButton).position.x / maxf(label.size.x, 1.0))
		label.accept_event()


func _unhandled_input(event: InputEvent) -> void:
	if handle(event):
		get_viewport().set_input_as_handled()


func _play(id: StringName) -> void:
	if sounds:
		AudioManager.sfx(id)
