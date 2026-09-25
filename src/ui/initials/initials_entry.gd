extends Control
## "NUOVO RECORD!": arcade initials entry (3 letters). UP/DOWN changes the
## letter, RIGHT/START confirms it, LEFT goes back. Saves and shows the table.

const ALPHABET := "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789 ."
const SLOTS := 3
const TIMEOUT := 30.0

@export var change_scene_when_done: bool = true

var letters: Array[int] = [0, 0, 0]
var cursor: int = 0
var saved_rank: int = -1

var _time: float = 0.0
var _slots: Array[Label] = []
var _done: bool = false


func _ready() -> void:
	get_tree().paused = false
	var bg := TextureRect.new()
	bg.texture = load("res://assets/backgrounds/skyline_far.png")
	bg.modulate = Color(0.5, 0.5, 0.6)
	add_child(bg)
	_add_label(tr("INITIALS_TITLE"), Vector2(0, 40), Color("#AF2318"), 16)
	_add_label("%06d" % GameManager.pending_score, Vector2(0, 70), Color("#FFE27A"), 16)
	for i in SLOTS:
		var slot := Label.new()
		slot.add_theme_font_size_override(&"font_size", 32)
		slot.position = Vector2(140 + i * 38, 104)
		add_child(slot)
		_slots.append(slot)
	_add_label(tr("INITIALS_HINT"), Vector2(0, 180), Color("#9FB4C8"), 8)
	_refresh()
	AudioManager.music(&"title")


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
	_done = true
	saved_rank = SaveManager.add_high_score(initials(), GameManager.pending_score)
	SaveManager.save_game()
	GameManager.last_rank = saved_rank
	GameManager.pending_score = 0
	if change_scene_when_done:
		SceneLoader.change_scene(Scenes.LEADERBOARD)


func _refresh() -> void:
	for i in SLOTS:
		_slots[i].text = ALPHABET[letters[i]] if ALPHABET[letters[i]] != " " else "_"
		_slots[i].modulate = Color("#FFE27A") if i == cursor else Color.WHITE


func _add_label(text: String, at: Vector2, color: Color, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.size = Vector2(384, font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_font_size_override(&"font_size", font_size)
	add_child(label)
	return label
