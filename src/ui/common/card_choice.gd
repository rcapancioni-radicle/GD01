class_name CardChoice
extends CanvasLayer
## Cards side by side: left/right to move, confirm or tap to choose. Each card is
## {"title": String, "lines": Array[String], "footer": String}. Used by the
## COMMESSA screens (project triangle, module choice).

signal picked(index: int)

const CARD_WIDTH := 112.0
const CARD_HEIGHT := 104.0
const GAP := 10.0

var title: String = ""
var cards: Array[Dictionary] = []
var index: int = 0
## Top of the cards (the title sits 20 px above).
var card_top: float = 60.0
## Pause the game while choosing (in a level); off on a menu screen.
var pause_tree: bool = true
## Dark veil behind the cards.
var veil: bool = true

var _panels: Array[PanelContainer] = []
var _done: bool = false


func _init() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	if pause_tree:
		get_tree().paused = true
	if veil:
		UiKit.veil(self, 0.9)
	if title != "":
		UiKit.label(self, title, Vector2(0, card_top - 20), Palette.RADICLE_RED)
	var total := cards.size() * CARD_WIDTH + (cards.size() - 1) * GAP
	for i in cards.size():
		var at := Vector2((UiKit.SCREEN.x - total) * 0.5 + i * (CARD_WIDTH + GAP), card_top)
		_panels.append(_card(cards[i], at))
		_panels[i].gui_input.connect(_on_card_input.bind(i))
	_refresh()
	AudioManager.sfx(&"menu_confirm")


func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	if event.is_action_pressed(&"ui_left"):
		select(index - 1)
	elif event.is_action_pressed(&"ui_right"):
		select(index + 1)
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"start"):
		choose()
	else:
		return
	get_viewport().set_input_as_handled()


func _on_card_input(event: InputEvent, i: int) -> void:
	if not _done and event is InputEventMouseButton and event.pressed:
		index = i
		_refresh()
		choose()


func select(i: int) -> void:
	index = clampi(i, 0, cards.size() - 1)
	AudioManager.sfx(&"menu_move")
	_refresh()


func choose() -> void:
	_done = true
	AudioManager.sfx(&"coin_insert")
	if pause_tree:
		get_tree().paused = false
	picked.emit(index)
	queue_free()


func _refresh() -> void:
	for i in _panels.size():
		var style := _panels[i].get_theme_stylebox(&"panel") as StyleBoxFlat
		style.border_color = Palette.GOLD if i == index else Palette.BORDER_IDLE


func _card(card: Dictionary, at: Vector2) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override(&"panel", UiKit.panel_style(Palette.BORDER_IDLE, Palette.NIGHT, 5, 2))
	panel.position = at
	panel.custom_minimum_size = Vector2(CARD_WIDTH, CARD_HEIGHT)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 6)
	panel.add_child(box)
	box.add_child(_line(card.get("title", ""), Palette.GOLD))
	for text: String in card.get("lines", []):
		box.add_child(_line(text, Color.WHITE))
	var footer: String = card.get("footer", "")
	if footer != "":
		var spacer := Control.new()
		spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
		box.add_child(spacer)
		box.add_child(_line(footer, Palette.CYAN))
	return panel


func _line(text: String, color: Color) -> Label:
	var label := Label.new()
	label.text = text
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.custom_minimum_size = Vector2(CARD_WIDTH - 12, 0)
	label.add_theme_color_override(&"font_color", color)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return label
