class_name PauseMenu
extends PanelContainer
## RIPRENDI / OPZIONI / TORNA AL TITOLO. Pauses the game while open; the
## options panel is a sibling (it takes the whole overlay).

signal quit_requested

var list: MenuList
var options: OptionsPanel


func _ready() -> void:
	add_theme_stylebox_override(&"panel", UiKit.panel_style())
	position = Vector2(112, 80)
	custom_minimum_size = Vector2(160, 64)
	visible = false
	list = MenuList.new()
	list.active = false
	add_child(list)
	list.set_rows([
		func() -> String: return tr("MENU_RESUME"),
		func() -> String: return tr("MENU_OPTIONS"),
		func() -> String: return tr("MENU_TO_TITLE"),
	] as Array[Callable])
	list.chosen.connect(_on_chosen)
	list.cancelled.connect(close)
	options = OptionsPanel.new()
	options.visible = false
	options.position = Vector2(56, 48)
	get_parent().add_child.call_deferred(options)
	options.closed.connect(_on_options_closed)


func open() -> void:
	get_tree().paused = true
	visible = true
	list.active = true
	list.index = 0
	list.refresh()


func close() -> void:
	visible = false
	list.active = false
	options.visible = false
	get_tree().paused = false


func is_open() -> bool:
	return visible or options.visible


func open_options() -> void:
	list.active = false
	visible = false
	options.open()


func _on_options_closed() -> void:
	visible = true
	list.active = true


func _on_chosen(row: int) -> void:
	match row:
		0:
			close()
		1:
			open_options()
		2:
			close()
			quit_requested.emit()
