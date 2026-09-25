class_name CharacterSelect
extends CanvasLayer
## "SCEGLI CHI GIOCA": the client or the client (woman), side by side, same size.
## Same gameplay, different look; the choice lasts for the whole run.

signal chosen(skin: StringName)

const SKINS: Array[StringName] = [&"client", &"client_f"]
const NAMES: Array[String] = ["CHOOSE_CLIENT", "CHOOSE_CLIENT_F"]

var index: int = 0

var _cards: Array[PanelContainer] = []
var _sprites: Array[AnimatedSprite2D] = []
var _done: bool = false


func _init() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	index = maxi(SKINS.find(GameManager.client_skin), 0)
	UiKit.veil(self, 0.92)
	UiKit.label(self, tr("CHOOSE_TITLE"), Vector2(0, 24), Palette.RADICLE_RED)
	for i in SKINS.size():
		var card := PanelContainer.new()
		var style := UiKit.panel_style(Palette.BORDER_IDLE, Palette.NIGHT, 0, 2)
		card.add_theme_stylebox_override(&"panel", style)
		card.position = Vector2(84 + i * 120, 48)
		card.custom_minimum_size = Vector2(96, 120)
		add_child(card)
		var sprite := SpriteSheets.make(SKINS[i], &"idle")
		sprite.scale = Vector2(2, 2)
		sprite.position = card.position + Vector2(48, 50)
		add_child(sprite)
		var label := Label.new()
		label.text = tr(NAMES[i])
		label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		label.position = card.position + Vector2(0, 104)
		label.size = Vector2(96, 8)
		add_child(label)
		card.gui_input.connect(_on_card_input.bind(i))
		_cards.append(card)
		_sprites.append(sprite)
	_refresh()


func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	if event.is_action_pressed(&"ui_left") or event.is_action_pressed(&"ui_right"):
		select(1 - index)
	elif event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"start"):
		choose()
	elif event.is_action_pressed(&"ui_cancel"):
		_done = true
		queue_free()
	else:
		return
	get_viewport().set_input_as_handled()


func _on_card_input(event: InputEvent, i: int) -> void:
	if not _done and event is InputEventMouseButton and event.pressed:
		index = i
		choose()


func select(i: int) -> void:
	index = clampi(i, 0, SKINS.size() - 1)
	AudioManager.sfx(&"menu_move")
	_refresh()


func choose() -> void:
	_done = true
	GameManager.client_skin = SKINS[index]
	AudioManager.sfx(&"menu_confirm")
	chosen.emit(SKINS[index])


func _refresh() -> void:
	for i in _cards.size():
		(_cards[i].get_theme_stylebox(&"panel") as StyleBoxFlat).border_color = Palette.GOLD if i == index else Palette.BORDER_IDLE
		_sprites[i].play(&"walk" if i == index else &"idle")
