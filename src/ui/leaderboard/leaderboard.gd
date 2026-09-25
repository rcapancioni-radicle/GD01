extends Control
## HIGH SCORES table. Highlights GameManager.last_rank (the entry just made).
## Leaves after a while (to the demo in attract mode) or on any button.

const SHOW_SECONDS := 8.0
const HIGHLIGHT := Color("#FFE27A")

@export var change_scene_when_done: bool = true

var _time: float = 0.0
var _rows: Array[Label] = []


func _ready() -> void:
	get_tree().paused = false
	var bg := TextureRect.new()
	bg.texture = load("res://assets/backgrounds/skyline_far.png")
	bg.modulate = Color(0.5, 0.5, 0.6)
	add_child(bg)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/brand/radicle_logo_title.png")
	logo.position = Vector2(144, 8)
	logo.scale = Vector2(0.5, 0.5)
	add_child(logo)
	var title := Label.new()
	title.text = tr("LEADERBOARD_TITLE")
	title.add_theme_color_override(&"font_color", Color("#AF2318"))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.size = Vector2(384, 8)
	title.position = Vector2(0, 48)
	add_child(title)
	var site := Label.new()
	site.text = GameManager.brand_line()
	site.add_theme_color_override(&"font_color", Color("#9FB4C8"))
	site.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	site.size = Vector2(384, 8)
	site.position = Vector2(0, 212)
	add_child(site)
	var qr := TextureRect.new()
	qr.texture = load("res://assets/brand/qr_radicle.png")
	qr.scale = Vector2(2, 2)
	qr.position = Vector2(318, 142)
	add_child(qr)
	var table := SaveManager.get_high_scores()
	for i in table.size():
		var row := Label.new()
		row.text = "%2d.  %s   %06d" % [i + 1, table[i]["initials"], table[i]["score"]]
		row.position = Vector2(112, 66 + i * 14)
		if i == GameManager.last_rank:
			row.modulate = HIGHLIGHT
		add_child(row)
		_rows.append(row)
	AudioManager.music(&"title")


func _process(delta: float) -> void:
	_time += delta
	if GameManager.last_rank >= 0 and GameManager.last_rank < _rows.size():
		_rows[GameManager.last_rank].visible = int(_time * 4.0) % 2 == 0
	if _time >= SHOW_SECONDS:
		_leave(Scenes.HOW_TO_PLAY if GameManager.attract_mode else Scenes.TITLE)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and not event is InputEventMouseMotion:
		GameManager.attract_mode = false
		_leave(Scenes.TITLE)


func row_texts() -> PackedStringArray:
	var out := PackedStringArray()
	for row in _rows:
		out.append(row.text)
	return out


func _leave(path: String) -> void:
	if change_scene_when_done and not SceneLoader.is_busy():
		set_process(false)
		SceneLoader.change_scene(path)
