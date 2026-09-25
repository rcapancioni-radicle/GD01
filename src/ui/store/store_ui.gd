class_name StoreUI
extends CanvasLayer
## Radicle Store screen: pauses the game, lists the items with their price,
## buys with budget. Closes with BACK / cancel.

signal closed

const ITEMS_DIR := "res://src/data/store/"
const ITEM_ORDER: Array[StringName] = [&"erp", &"crm", &"db", &"firewall", &"backup", &"patch", &"extension"]

var items: Array[StoreItem] = []

var _menu: MenuList
var _budget: Label
var _description: Label
var _message: Label


func _init() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	for id in ITEM_ORDER:
		items.append(load(ITEMS_DIR + String(id) + ".tres") as StoreItem)
	var panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.063, 0.078, 0.122, 0.97)
	style.border_color = Color("#AF2318")
	style.set_border_width_all(1)
	style.set_content_margin_all(8)
	panel.add_theme_stylebox_override(&"panel", style)
	panel.position = Vector2(24, 16)
	panel.custom_minimum_size = Vector2(336, 192)
	add_child(panel)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 5)
	panel.add_child(box)
	var header := HBoxContainer.new()
	box.add_child(header)
	var title := Label.new()
	title.text = tr("STORE_TITLE")
	title.add_theme_color_override(&"font_color", Color("#AF2318"))
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(title)
	_budget = Label.new()
	_budget.add_theme_color_override(&"font_color", Color("#FFE27A"))
	header.add_child(_budget)
	_menu = MenuList.new()
	_menu.add_theme_constant_override(&"separation", 3)
	box.add_child(_menu)
	var rows: Array[Callable] = []
	for item in items:
		rows.append(_row_text.bind(item))
	rows.append(func() -> String: return tr("MENU_BACK"))
	_menu.set_rows(rows)
	_menu.chosen.connect(_on_chosen)
	_menu.moved.connect(func(_i: int) -> void: _update_details())
	_menu.cancelled.connect(close)
	_description = Label.new()
	_description.autowrap_mode = TextServer.AUTOWRAP_WORD
	_description.custom_minimum_size = Vector2(320, 16)
	_description.add_theme_color_override(&"font_color", Color("#9FB4C8"))
	box.add_child(_description)
	_message = Label.new()
	_message.add_theme_color_override(&"font_color", Color("#5CE08A"))
	box.add_child(_message)
	get_tree().paused = true
	_update_details()


func menu() -> MenuList:
	return _menu


func close() -> void:
	get_tree().paused = false
	closed.emit()
	queue_free()


## Buys the item at `index` (exposed for tests). Returns true on success.
func buy(index: int) -> bool:
	var item := items[index]
	if GameManager.is_sold_out(item):
		_message.text = tr("STORE_SOLD_OUT")
	elif not GameManager.buy(item):
		_message.text = tr("STORE_NO_BUDGET")
	else:
		_message.text = tr("STORE_THANKS")
		AudioManager.sfx(&"buy")
		_update_details()
		return true
	AudioManager.sfx(&"denied")
	return false


func _row_text(item: StoreItem) -> String:
	var price := tr("STORE_SOLD_OUT") if GameManager.is_sold_out(item) else "%4d" % item.price
	return "%-16s %s" % [tr(item.name_key), price]


func _update_details() -> void:
	_budget.text = tr("STORE_BUDGET") % GameManager.budget
	_description.text = tr(items[_menu.index].description_key) if _menu.index < items.size() else ""
	for i in items.size():
		_menu.set_row_enabled(i, GameManager.can_buy(items[i]))
	_menu.refresh()


func _on_chosen(index: int) -> void:
	if index >= items.size():
		close()
	else:
		buy(index)
