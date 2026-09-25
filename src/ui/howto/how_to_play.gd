extends Control
## HOW TO PLAY: controls, pickups and the goal. Part of the attract loop
## (leaderboard -> how to play -> demo) and reachable from the title menu.

const SHOW_SECONDS := 9.0
const CONTROLS: Array[String] = ["HOWTO_MOVE", "HOWTO_JUMP", "HOWTO_ATTACK", "HOWTO_SELECT", "HOWTO_DOWN", "HOWTO_UP", "HOWTO_PAUSE"]
## [sprite id, animation, text key]
const ITEMS: Array = [
	[&"budget", &"idle", "HOWTO_BUDGET"], [&"record", &"idle", "HOWTO_RECORD"],
	[&"badge", &"idle", "HOWTO_BADGE"], [&"patch", &"idle", "HOWTO_PATCH"],
	[&"backup", &"idle", "HOWTO_BACKUP"], [&"commit_terminal", &"committed", "HOWTO_COMMIT"],
]

@export var change_scene_when_done: bool = true

var _time: float = 0.0


func _ready() -> void:
	get_tree().paused = false
	UiKit.background(self, "res://assets/backgrounds/skyline_far.png", Color(0.45, 0.45, 0.55))
	UiKit.label(self, tr("HOWTO_TITLE"), Vector2(0, 8), Palette.RADICLE_RED)
	for i in CONTROLS.size():
		UiKit.label(self, tr(CONTROLS[i]), Vector2(16, 30 + i * 13), Color.WHITE, 8, false)
	UiKit.label(self, tr("HOWTO_PAD"), Vector2(16, 126), Palette.STEEL, 8, false)
	for i in ITEMS.size():
		var item: Array = ITEMS[i]
		var icon := AnimatedSprite2D.new()
		icon.sprite_frames = SpriteSheets.get_frames(item[0])
		icon.play(item[1])
		icon.position = Vector2(218, 34 + i * 15)
		if item[0] == &"commit_terminal":
			icon.scale = Vector2(0.5, 0.5)
		add_child(icon)
		UiKit.label(self, tr(item[2]), Vector2(228, 30 + i * 15), Palette.GOLD, 8, false)
	var goal := Label.new()
	goal.text = tr("HOWTO_GOAL")
	goal.autowrap_mode = TextServer.AUTOWRAP_WORD
	goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	goal.position = Vector2(16, 146)
	goal.custom_minimum_size = Vector2(352, 0)
	goal.size = Vector2(352, 24)
	add_child(goal)
	var client := AnimatedSprite2D.new()
	client.sprite_frames = SpriteSheets.get_frames(GameManager.client_skin)
	client.play(&"walk")
	client.position = Vector2(192, 196)
	add_child(client)
	UiKit.label(self, GameManager.brand_line(), Vector2(0, 212), Palette.STEEL)
	AudioManager.music(&"title")


func _process(delta: float) -> void:
	_time += delta
	if _time >= SHOW_SECONDS:
		_leave(Scenes.DEMO if GameManager.attract_mode else Scenes.TITLE)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo() and not event is InputEventMouseMotion:
		GameManager.attract_mode = false
		_leave(Scenes.TITLE)


func _leave(path: String) -> void:
	if change_scene_when_done and not SceneLoader.is_busy():
		set_process(false)
		SceneLoader.change_scene(path)
