extends Control
## "NUOVO RECORD!": initials entry (3 letters). An on-screen keyboard (tap a key: it
## types and moves on; < deletes, OK saves) for phones and mice; UP/DOWN, RIGHT/START
## and LEFT for keys and pads, like the arcades. The last initials come pre-filled, so
## a returning player only taps OK. Saves and shows the table.
## Play-tested: "on the phone the letters were hard".

const ALPHABET := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ."
const SLOTS := 3
const TIMEOUT := 30.0
## On-screen keyboard rows (the last row: delete and OK).
const KEY_ROWS := ["ABCDEFGHIJKL", "MNOPQRSTUVWX", "YZ0123456789"]
const KEY_SIZE := Vector2(26, 18)
const KEY_GAP := 3.0
const KEYS_TOP := 104.0

@export var change_scene_when_done: bool = true

var letters: Array[int] = [0, 0, 0]
var cursor: int = 0
var saved_rank: int = -1

var _time: float = 0.0
var _slots: Array[Label] = []
var _done: bool = false


func _ready() -> void:
	get_tree().paused = false
	UiKit.background(self, "res://assets/backgrounds/skyline_far.png", Color(0.5, 0.5, 0.6))
	UiKit.label(self, tr("INITIALS_TITLE"), Vector2(0, 10), Palette.RADICLE_RED, 16)
	UiKit.label(self, "%06d" % GameManager.pending_score, Vector2(0, 32), Palette.GOLD, 16)
	var last := String(SaveManager.get_setting("last_initials", ""))
	if last.length() == SLOTS:
		for i in SLOTS:
			letters[i] = maxi(ALPHABET.find(last[i]), 0)
	for i in SLOTS:
		var slot := Label.new()
		slot.add_theme_font_size_override(&"font_size", 32)
		slot.position = Vector2(140 + i * 38, 54)
		slot.mouse_filter = Control.MOUSE_FILTER_STOP
		slot.custom_minimum_size = Vector2(32, 40)
		slot.gui_input.connect(_on_slot_input.bind(i, slot))
		add_child(slot)
		_slots.append(slot)
	_build_keyboard()
	UiKit.label(self, tr("INITIALS_HINT"), Vector2(0, 212), Palette.STEEL, 8)
	_refresh()
	AudioManager.music(&"title")


func _build_keyboard() -> void:
	var rows: Array[String] = []
	rows.append_array(KEY_ROWS)
	for r in rows.size():
		var keys: String = rows[r]
		var width := keys.length() * (KEY_SIZE.x + KEY_GAP) - KEY_GAP
		for k in keys.length():
			var at := Vector2((UiKit.SCREEN.x - width) * 0.5 + k * (KEY_SIZE.x + KEY_GAP), KEYS_TOP + r * (KEY_SIZE.y + KEY_GAP))
			_key(keys[k], at, KEY_SIZE, type_char.bind(keys[k]))
	var y := KEYS_TOP + rows.size() * (KEY_SIZE.y + KEY_GAP)
	_key("<", Vector2(96, y), Vector2(56, KEY_SIZE.y), backspace)
	_key(tr("INITIALS_OK"), Vector2(232, y), Vector2(56, KEY_SIZE.y), confirm, Palette.GOLD)


func _key(text: String, at: Vector2, size: Vector2, action: Callable, color: Color = Color.WHITE) -> Label:
	var key := Label.new()
	key.text = text
	key.position = at
	key.size = size
	key.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	key.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	key.add_theme_color_override(&"font_color", color)
	key.add_theme_stylebox_override(&"normal", UiKit.panel_style(Palette.STEEL, Palette.PANEL, 0))
	key.mouse_filter = Control.MOUSE_FILTER_STOP
	key.gui_input.connect(_on_key_input.bind(action))
	add_child(key)
	return key


func _on_key_input(event: InputEvent, action: Callable) -> void:
	if _done or not (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT):
		return
	_time = 0.0
	action.call()


## Types a character in the current slot and moves on (the keyboard keys).
func type_char(ch: String) -> void:
	letters[cursor] = maxi(ALPHABET.find(ch), 0)
	AudioManager.sfx(&"menu_move")
	cursor = mini(cursor + 1, SLOTS - 1)
	_refresh()


## Back one slot and clears it.
func backspace() -> void:
	if cursor > 0 and ALPHABET[letters[cursor]] == " ":
		cursor -= 1
	letters[cursor] = ALPHABET.find(" ")
	AudioManager.sfx(&"menu_back")
	_refresh()


func _process(delta: float) -> void:
	_time += delta
	for i in SLOTS:
		_slots[i].visible = i != cursor or int(_time * 4.0) % 2 == 0
	if _time >= TIMEOUT and not _done:
		confirm()


func _unhandled_input(event: InputEvent) -> void:
	if _done:
		return
	if event.is_action_pressed(&"ui_up", true):
		change_letter(1)
	elif event.is_action_pressed(&"ui_down", true):
		change_letter(-1)
	elif event.is_action_pressed(&"ui_left"):
		cursor = maxi(cursor - 1, 0)
		AudioManager.sfx(&"menu_back")
	elif event.is_action_pressed(&"ui_right") or event.is_action_pressed(&"ui_accept") or event.is_action_pressed(&"start"):
		next()
	else:
		return
	_refresh()
	get_viewport().set_input_as_handled()


func _on_slot_input(event: InputEvent, i: int, slot: Label) -> void:
	if _done or not (event is InputEventMouseButton and event.pressed):
		return
	cursor = i
	change_letter(1 if (event as InputEventMouseButton).position.y < slot.size.y * 0.5 else -1)


func initials() -> String:
	var out := ""
	for i in letters:
		out += ALPHABET[i]
	return out


func change_letter(direction: int) -> void:
	letters[cursor] = wrapi(letters[cursor] + direction, 0, ALPHABET.length())
	AudioManager.sfx(&"menu_move")
	_refresh()


func next() -> void:
	AudioManager.sfx(&"menu_confirm")
	if cursor < SLOTS - 1:
		cursor += 1
		_refresh()
	else:
		confirm()


func confirm() -> void:
	if _done:
		return
	_done = true
	SaveManager.set_setting("last_initials", initials())
	saved_rank = SaveManager.add_high_score(initials(), GameManager.pending_score)
	SaveManager.save_game()
	GameManager.last_rank = saved_rank
	GameManager.pending_score = 0
	if change_scene_when_done:
		SceneLoader.change_scene(Scenes.LEADERBOARD)


func _refresh() -> void:
	for i in SLOTS:
		_slots[i].text = ALPHABET[letters[i]] if ALPHABET[letters[i]] != " " else "_"
		_slots[i].modulate = Palette.GOLD if i == cursor else Color.WHITE
