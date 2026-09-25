extends Node
## Attract mode demo: level 1 played by a scripted input sequence, with a DEMO
## overlay, the Radicle claim and PRESS START. Any button returns to the title.

const LEVEL := preload("res://src/level/level_1/level_1.tscn")
const DURATION := 22.0
const R := Vector2.RIGHT
const L := Vector2.LEFT
const U := Vector2.UP
const D := Vector2.DOWN

@export var change_scene_when_done: bool = true

var level: Level
var _time: float = 0.0
var _demo_label: Label
var _start_label: Label


static func steps() -> Array[Dictionary]:
	var s: Array[Dictionary] = [{"t": 0.6}, {"t": 2.2, "move": R}]
	for i in 6:                                   # wait for the Micromanager, swinging
		s.append({"t": 0.3, "attack": true})
	s.append_array([
		{"t": 1.5, "move": R},                    # to the ladder
		{"t": 1.6, "move": U},                    # up to the mezzanine
		{"t": 2.1, "move": R},                    # budget, record and the badge
		{"t": 1.1, "move": R},                    # drop down to the locked cabinet
		{"t": 0.6},
		{"t": 0.8, "move": R},                    # COMMIT
		{"t": 1.0},
		{"t": 1.6, "move": R},                    # into the open space
	])
	for i in 5:
		s.append({"t": 0.3, "attack": true})
	s.append_array([{"t": 2.0, "move": R}, {"t": 0.5, "move": R, "jump": true}, {"t": 2.0, "move": R}])
	return s


## The demo alternates the two clients.
static var _runs: int = 0


func _ready() -> void:
	get_tree().paused = false
	GameManager.reset_run()
	GameManager.client_skin = CharacterSelect.SKINS[_runs % CharacterSelect.SKINS.size()]
	_runs += 1
	level = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child(level)
	level.player.health.invulnerable = true
	var timeline := InputTimeline.new()
	add_child(timeline)
	timeline.start(level.player, steps())
	var overlay := CanvasLayer.new()
	overlay.layer = 30
	add_child(overlay)
	_demo_label = _label(overlay, tr("DEMO_LABEL"), Vector2(0, 50), Color("#AF2318"), 16)
	_label(overlay, GameManager.brand_line(), Vector2(0, 196), Color.WHITE, 8)
	_start_label = _label(overlay, tr("TITLE_PRESS_START"), Vector2(0, 208), Color("#FFE27A"), 8)


func _process(delta: float) -> void:
	_time += delta
	_demo_label.visible = int(_time * 2.0) % 2 == 0
	_start_label.visible = int(_time * 2.0) % 2 == 1
	if _time >= DURATION:
		_leave()


func _input(event: InputEvent) -> void:
	# Any real button ends the demo (before the HUD can open its pause menu).
	if event.is_pressed() and not event.is_echo() and not event is InputEventMouseMotion:
		get_viewport().set_input_as_handled()
		GameManager.attract_mode = false
		_leave()


func _leave() -> void:
	set_process(false)
	if change_scene_when_done and not SceneLoader.is_busy():
		AudioManager.music(&"")
		SceneLoader.change_scene(Scenes.TITLE)


func _label(parent: Node, text: String, at: Vector2, color: Color, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.size = Vector2(384, font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_font_size_override(&"font_size", font_size)
	label.add_theme_color_override(&"font_outline_color", Color("#101420"))
	label.add_theme_constant_override(&"outline_size", 4)
	parent.add_child(label)
	return label
