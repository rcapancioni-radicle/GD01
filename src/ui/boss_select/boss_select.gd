class_name BossSelect
extends CanvasLayer
## "SCEGLI IL TUO AVVERSARIO": the two partners side by side, same size, in
## alphabetical order (peers). A partner already beaten carries his stamp and
## can't be chosen again. Pauses the game until a choice is made.

signal chosen(boss_id: StringName)

const CARD_SIZE := Vector2(140, 150)
const INFO := {
	&"angelo": {"role": "SELECT_ANGELO_ROLE", "floor": "SELECT_ANGELO_FLOOR", "stamp": "SELECT_STAMP_RELEASED"},
	&"roberto": {"role": "SELECT_ROBERTO_ROLE", "floor": "SELECT_ROBERTO_FLOOR", "stamp": "SELECT_STAMP_SIGNED"},
}

var boss_ids: Array[StringName] = []
var index: int = 0

var _cards: Array[PanelContainer] = []
var _done: bool = false


func _init() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	get_tree().paused = true
	boss_ids = GameManager.config.boss_ids.duplicate()
	var shade := ColorRect.new()
	shade.color = Color(0.03, 0.04, 0.07, 0.9)
	shade.size = Vector2(384, 224)
	add_child(shade)
	var title := Label.new()
	title.text = tr("SELECT_TITLE")
	title.add_theme_color_override(&"font_color", Color("#AF2318"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size = Vector2(384, 8)
	title.position = Vector2(0, 14)
	add_child(title)
	for i in boss_ids.size():
		_cards.append(_card(boss_ids[i], Vector2(40 + i * 164, 36)))
	# Start on the first partner still to face.
	for i in boss_ids.size():
		if not GameManager.is_boss_defeated(boss_ids[i]):
			index = i
			break
	_refresh()
	AudioManager.sfx(&"menu_confirm")


func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	if event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"ui_right"):
		select(1 - index)
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"start"):
		choose()
	else:
		return
	get_viewport().set_input_as_handled()


func select(i: int) -> void:
	index = clampi(i, 0, boss_ids.size() - 1)
	AudioManager.sfx(&"menu_move")
	_refresh()


## Confirms the highlighted partner. Returns false if he is already beaten.
func choose() -> bool:
	var id := boss_ids[index]
	if GameManager.is_boss_defeated(id):
		AudioManager.sfx(&"denied")
		return false
	_done = true
	AudioManager.sfx(&"coin_insert")
	get_tree().paused = false
	chosen.emit(id)
	return true


func _refresh() -> void:
	for i in _cards.size():
		var style := _cards[i].get_theme_stylebox(&"panel") as StyleBoxFlat
		style.border_color = Color("#FFE27A") if i == index else Color("#3A4250")


func _card(id: StringName, at: Vector2) -> PanelContainer:
	var card := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color("#10141F")
	style.set_border_width_all(2)
	style.set_content_margin_all(6)
	card.add_theme_stylebox_override(&"panel", style)
	card.position = at
	card.custom_minimum_size = CARD_SIZE
	add_child(card)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(box)
	var portrait := TextureRect.new()
	portrait.texture = SpriteSheets.get_frames(id).get_frame_texture(&"idle", 0)
	portrait.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	portrait.custom_minimum_size = Vector2(128, 96)
	box.add_child(portrait)
	for line: String in [String(id).to_upper(), tr(INFO[id]["role"]), tr(INFO[id]["floor"])]:
		var label := Label.new()
		label.text = line
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		box.add_child(label)
	(box.get_child(1) as Label).add_theme_color_override(&"font_color", Color("#FFE27A"))
	(box.get_child(3) as Label).add_theme_color_override(&"font_color", Color("#9FB4C8"))
	if GameManager.is_boss_defeated(id):
		portrait.modulate = Color(0.45, 0.45, 0.5)
		var stamp := Label.new()
		stamp.text = tr(INFO[id]["stamp"])
		stamp.add_theme_color_override(&"font_color", Color("#AF2318"))
		stamp.add_theme_color_override(&"font_outline_color", Color.WHITE)
		stamp.add_theme_constant_override(&"outline_size", 3)
		stamp.add_theme_font_size_override(&"font_size", 16)
		stamp.rotation = -0.25
		stamp.position = Vector2(6, 52)
		card.add_child(stamp)
	return card
