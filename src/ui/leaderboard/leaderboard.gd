extends Control
## HIGH SCORES table. Highlights GameManager.last_rank (the entry just made).
## Leaves after a while (to the demo in attract mode) or on any button.

const SHOW_SECONDS := 8.0
const HIGHLIGHT := Palette.GOLD

@export var change_scene_when_done: bool = true

var _time: float = 0.0
var _rows: Array[Label] = []
var _qr: TextureRect


func _ready() -> void:
	get_tree().paused = false
	UiKit.background(self, "res://assets/backgrounds/skyline_far.png", Color(0.5, 0.5, 0.6))
	var logo := TextureRect.new()
	logo.texture = load("res://assets/brand/radicle_logo_pixel.png")
	logo.position = Vector2(144, 8)
	logo.scale = Vector2(0.5, 0.5)
	add_child(logo)
	UiKit.label(self, tr("LEADERBOARD_TITLE"), Vector2(0, 48), Palette.RADICLE_RED)
	UiKit.label(self, GameManager.brand_line(), Vector2(0, 212), Palette.STEEL)
	var qr_size := UiKit.contact_qr_size()
	_qr = UiKit.contact_qr(self, Vector2(UiKit.SCREEN.x - qr_size.x - 4, 210 - qr_size.y))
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


func _input(event: InputEvent) -> void:
	if UiKit.is_contact_click(event, _qr):
		return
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
