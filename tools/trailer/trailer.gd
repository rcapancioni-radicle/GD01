extends Node
## 30-second promo trailer (LinkedIn / YouTube), recorded with Movie Maker by
## tools/make_trailer.sh. Scripted shots of the real game, big captions for muted
## autoplay, the red logo and the claim at the end. The music is added by the
## script (one continuous track); here the music bus is muted, SFX stay.

const LEVEL_1 := "res://src/level/level_1/level_1.tscn"
const BRIEFING := "res://src/ui/commessa/commessa_briefing.tscn"
const COMMESSA := "res://src/level/commessa/commessa_level.tscn"
const R := Vector2.RIGHT
## Visible width (game px) of the square cut.
const SQUARE_WIDTH := 224.0

## [start frame, shot method]
const SHOTS := [
	[0, &"_shot_logo"],
	[150, &"_shot_action"],
	[750, &"_shot_briefing"],
	[900, &"_shot_warehouse"],
	[1080, &"_shot_developer"],
	[1290, &"_shot_salesman"],
	[1500, &"_shot_end"],
]
## [from, to, caption key]
const CAPTIONS := [
	[180, 440, "TRAILER_CAP_MANAGERS"],
	[450, 740, "TRAILER_CAP_CHARGED"],
	[905, 1070, "TRAILER_CAP_COMMESSA"],
	[1085, 1490, "TRAILER_CAP_PARTNERS"],
]

@export var trace: bool = false
## Square cut (1:1, LinkedIn feed): the encoder keeps the centre 224 px, so texts and
## the end card are laid out inside it ("-- square" on the command line).
@export var square: bool = false

var _frame: int = 0
var _screen: Node
var _level: Level
var _caption: Label
var _layer: CanvasLayer


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	trace = trace or "trace" in OS.get_cmdline_user_args()
	square = square or "square" in OS.get_cmdline_user_args()
	SaveManager.save_path = "user://trailer_save.json"   # never touch the real bests
	SaveManager.reset()
	AudioManager.set_bus_volume(AudioManager.MUSIC_BUS, 0.0)
	GameManager.config.idle_return_seconds = 0.0
	_layer = CanvasLayer.new()
	_layer.layer = 60
	add_child(_layer)
	# Upper third, under the HUD: in the game shots it is mostly sky and windows.
	_caption = UiKit.label(_layer, "", Vector2(0, 62), Color.WHITE, 16)
	_caption.autowrap_mode = TextServer.AUTOWRAP_WORD
	_caption.custom_minimum_size = Vector2(UiKit.SCREEN.x - 16, 0)
	var width := SQUARE_WIDTH - 8.0 if square else UiKit.SCREEN.x - 16.0
	_caption.custom_minimum_size = Vector2(width, 0)
	_caption.position.x = (UiKit.SCREEN.x - width) * 0.5
	_caption.size = Vector2(width, 16)
	_caption.add_theme_constant_override(&"line_spacing", 4)
	UiKit.outline(_caption, Palette.INK, 6)


func _physics_process(_delta: float) -> void:
	for shot: Array in SHOTS:
		if _frame == shot[0]:
			call(shot[1])
	# The phase banner of the commessa would sit under the caption.
	if _level and is_instance_valid(_level) and _level is CommessaLevel:
		(_level.hud.get_node("%Banner") as CanvasItem).visible = false
	_caption.text = ""
	for c: Array in CAPTIONS:
		if _frame >= c[0] and _frame < c[1]:
			_caption.text = tr(c[2])
	if trace and _level and is_instance_valid(_level) and _frame % 15 == 0:
		var line := "%d P x=%.0f %s" % [_frame, _level.player.global_position.x, _level.player.state_machine.current_state_name()]
		for e in get_tree().get_nodes_in_group(&"enemies"):
			line += " | %s x=%.0f %s hp=%d" % [(e as Enemy).data.id, (e as Enemy).global_position.x,
					(e as Enemy).state_machine.current_state_name(), (e as Enemy).health.current]
		print(line)
	_frame += 1


func _show(node: Node) -> void:
	if _screen and is_instance_valid(_screen):
		_screen.queue_free()
	_screen = node
	_level = node as Level
	add_child(node)
	move_child(node, 0)
	get_tree().paused = false


func _load_level(path: String) -> Level:
	var level: Level = load(path).instantiate()
	level.end_of_level_side_effects = false
	_show(level)
	level.player.health.invulnerable = true
	level.hud.get_node("%Debug").visible = false
	return level


func _play(steps: Array[Dictionary]) -> void:
	var timeline := InputTimeline.new()
	_level.add_child(timeline)
	timeline.start(_level.player, steps)


# --- Shots ---

func _shot_logo() -> void:
	var card := _card()
	var logo := TextureRect.new()
	logo.texture = load("res://assets/brand/radicle_logo_pixel.png")
	logo.position = Vector2(96, 58)
	logo.modulate.a = 0.0
	card.add_child(logo)
	var fade := logo.create_tween()
	fade.tween_property(logo, "modulate:a", 1.0, 0.8)
	UiKit.label(card, tr("TITLE_SUBTITLE"), Vector2(0, 134), Color.WHITE, 16)
	_wrapped(card, tr("TRAILER_CAP_GENRE"), 160.0, Palette.STEEL, 8)


func _shot_action() -> void:
	GameManager.reset_run()
	_load_level(LEVEL_1)
	_play([
		{"t": 0.4},
		{"t": 1.0, "move": R},
		{"t": 0.3, "dash": true},
		{"t": 0.5, "move": R},
		{"t": 0.3, "attack": true},
		{"t": 0.3, "attack": true},
		{"t": 1.3, "attack": true, "hold": true},
		{"t": 0.5},
		{"t": 1.2, "move": R},
		{"t": 0.3, "dash": true},
		{"t": 0.3, "attack": true},
		{"t": 1.4, "attack": true, "hold": true},
		{"t": 0.6},
	])


func _shot_briefing() -> void:
	GameManager.reset_run()
	var run := CommessaRun.create(CommessaConfig.default(), _logistics_seed(), false)
	GameManager.commessa = run
	var briefing: CommessaBriefing = load(BRIEFING).instantiate()
	briefing.change_scene_on_choice = false
	_show(briefing)


func _shot_warehouse() -> void:
	var run := GameManager.commessa
	run.triangle = CommessaConfig.default().triangles[1]
	_load_level(COMMESSA)
	_level.player.global_position.x += 24 * 16
	_level.player.get_node("Camera").reset_smoothing()
	_play([{"t": 1.2, "move": R}, {"t": 0.3, "attack": true}, {"t": 1.5, "move": R}])


func _shot_developer() -> void:
	_boss_shot(Scenes.BRANCHES[&"angelo"])


func _shot_salesman() -> void:
	_boss_shot(Scenes.BRANCHES[&"roberto"])


func _boss_shot(path: String) -> void:
	GameManager.reset_run()
	_load_level(path)
	var p := _level.player
	p.global_position = Vector2(_level.arena_rect.position.x + 170.0, _level.arena_rect.end.y - 1.0)
	p.get_node("Camera").reset_smoothing()
	_play([{"t": 1.0, "move": R}, {"t": 0.3, "attack": true}, {"t": 0.3, "attack": true}, {"t": 2.0}])


func _shot_end() -> void:
	var card := _card()
	var side := 100.0 if square else 52.0
	var feet := 186.0 if square else 150.0
	UiKit.sprite(card, &"angelo", Vector2(side, feet))
	UiKit.sprite(card, &"roberto", Vector2(UiKit.SCREEN.x - side, feet)).flip_h = true
	var logo := TextureRect.new()
	logo.texture = load("res://assets/brand/radicle_logo_pixel.png")
	logo.position = Vector2(96, 18 if square else 24)
	card.add_child(logo)
	var y := _wrapped(card, GameManager.config.brand_claim, 84.0 if square else 96.0, Color.WHITE, 16)
	UiKit.label(card, GameManager.config.brand_site.to_upper(), Vector2(0, y + 8), Palette.GOLD, 16)
	var qr := TextureRect.new()
	qr.texture = load("res://assets/brand/qr_radicle.png")
	qr.position = Vector2(192 - 24, y + 32)
	qr.custom_minimum_size = Vector2(48, 48)
	qr.size = Vector2(48, 48)
	qr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	card.add_child(qr)


## A centred text wrapped to the visible width; returns the y under it.
func _wrapped(parent: Node, text: String, y: float, color: Color, font_size: int) -> float:
	var width := SQUARE_WIDTH - 8.0 if square else UiKit.SCREEN.x - 16.0
	var label := UiKit.label(parent, text, Vector2(0, y), color, font_size)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD
	label.custom_minimum_size = Vector2(width, 0)
	label.position.x = (UiKit.SCREEN.x - width) * 0.5
	label.size = Vector2(width, font_size)
	var lines := ceili(text.length() * font_size / width)
	return y + lines * (font_size + 4)


## A full-screen card over the night skyline.
func _card() -> Control:
	var card := Control.new()
	card.size = UiKit.SCREEN
	UiKit.background(card, "res://assets/backgrounds/skyline_far.png", Color(0.5, 0.5, 0.6))
	_show(card)
	return card


func _logistics_seed() -> int:
	var seed_value := 1
	while CommessaRun.create(CommessaConfig.default(), seed_value, false).sector.id != &"logistics":
		seed_value += 1
	return seed_value
