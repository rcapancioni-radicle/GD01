extends Control
## Joint finale: Angelo and Roberto together at the Database. The client's
## records flow up the roots into the Database, Angelo delivers the software,
## Roberto the invoice: "PROGETTO CONSEGNATO… E FATTURATO!". Final tally,
## Radicle logo, claim and website, then initials/leaderboard.

const DATA_BONUS := 100
const ICON_BONUS := 1000
const RECORDS_FLOWING := 12
## Timeline (seconds).
const T_ANGELO := 0.8
const T_DELIVERED := 3.0
const T_INVOICE := 4.8
const T_TALLY := 7.0
const T_BRAND := 10.0
const T_END := 16.0

@export var change_scene_when_done: bool = true

var bonus: int = 0

var _time: float = 0.0
var _done: bool = false
var _line: Label
var _big: Label
var _tally: Label
var _brand: Control
var _client: AnimatedSprite2D
var _roberto: AnimatedSprite2D
var _steps_done: Dictionary[String, bool] = {}


func _ready() -> void:
	get_tree().paused = false
	var bg := TextureRect.new()
	bg.texture = load("res://assets/backgrounds/wall_radicle.png")
	add_child(bg)
	var floor_rect := ColorRect.new()
	floor_rect.color = Color("#10141F")
	floor_rect.position = Vector2(0, 200)
	floor_rect.size = Vector2(384, 24)
	add_child(floor_rect)
	var line := ColorRect.new()
	line.color = Color("#AF2318")
	line.position = Vector2(0, 200)
	line.size = Vector2(384, 1)
	add_child(line)
	_sprite(&"database", Vector2(192, 144))
	_sprite(&"angelo", Vector2(84, 152))
	_roberto = _sprite(&"roberto", Vector2(300, 152))
	_roberto.flip_h = true
	_client = _sprite(GameManager.client_skin, Vector2(150, 176))
	_line = _label("", Vector2(0, 8), Color.WHITE, 8)
	_line.autowrap_mode = TextServer.AUTOWRAP_WORD
	_line.size = Vector2(344, 24)
	_line.position = Vector2(20, 8)
	_big = _label("", Vector2(0, 36), Color.WHITE, 16)
	_big.add_theme_color_override(&"font_outline_color", Color("#AF2318"))
	_big.add_theme_constant_override(&"outline_size", 4)
	_tally = _label("", Vector2(0, 36), Color("#FFE27A"), 8)
	_brand = Control.new()
	_brand.visible = false
	add_child(_brand)
	var veil := ColorRect.new()
	veil.color = Color(0.03, 0.04, 0.07, 0.85)
	veil.size = Vector2(384, 224)
	_brand.add_child(veil)
	var logo := TextureRect.new()
	logo.texture = load("res://assets/brand/radicle_logo_title.png")
	logo.position = Vector2(96, 60)
	_brand.add_child(logo)
	var claim := _label(GameManager.brand_line(), Vector2(0, 126), Color.WHITE, 8)
	claim.reparent(_brand)
	var thanks := _label(tr("FINALE_THANKS"), Vector2(0, 140), Color("#9FB4C8"), 8)
	thanks.reparent(_brand)
	var qr := TextureRect.new()
	qr.texture = load("res://assets/brand/qr_radicle.png")
	qr.scale = Vector2(2, 2)
	qr.position = Vector2(163, 156)
	_brand.add_child(qr)
	AudioManager.music(&"finale")


func _process(delta: float) -> void:
	_time += delta
	_at(T_ANGELO, "angelo", func() -> void:
		_line.text = tr("FINALE_ANGELO")
		_flow_records())
	_at(T_DELIVERED, "delivered", func() -> void:
		_big.text = tr("FINALE_DELIVERED")
		AudioManager.sfx(&"commit"))
	_at(T_INVOICE, "invoice", func() -> void:
		_line.text = tr("FINALE_ROBERTO")
		_hand_invoice())
	_at(T_INVOICE + 1.2, "invoiced", func() -> void:
		_big.text = tr("FINALE_DELIVERED") + "\n" + tr("FINALE_INVOICED")
		_big.position.y = 28
		AudioManager.sfx(&"level_clear")
		Juice.shake(0.3))
	_at(T_TALLY, "tally", _show_tally)
	_at(T_BRAND, "brand", func() -> void:
		_big.text = ""
		_tally.text = ""
		_line.text = ""
		_brand.move_to_front()
		_brand.visible = true)
	if _time >= T_END:
		_finish()


func _unhandled_input(event: InputEvent) -> void:
	if _time >= T_BRAND and event.is_pressed() and not event.is_echo() and not event is InputEventMouseMotion:
		_finish()


## Final bonuses: data migrated % and icons freed.
func compute_bonus() -> int:
	return GameManager.records_percent() * DATA_BONUS + GameManager.icons_freed * ICON_BONUS


func _show_tally() -> void:
	_big.text = ""
	bonus = compute_bonus()
	GameManager.add_score(bonus)
	_tally.text = "\n".join(PackedStringArray([
		tr("FINALE_DATA") % GameManager.records_percent(),
		tr("FINALE_ICONS") % [GameManager.icons_freed, GameManager.config.icons_total],
		"",
		tr("FINALE_SCORE") % GameManager.score,
	]))
	AudioManager.sfx(&"coin")


func _flow_records() -> void:
	# Records rise from the client along the roots into the Database.
	var record_frames := SpriteSheets.get_frames(&"record")
	for i in RECORDS_FLOWING:
		var r := AnimatedSprite2D.new()
		r.sprite_frames = record_frames
		r.play(&"idle")
		r.position = _client.position + Vector2(0, 8)
		r.modulate.a = 0.0
		add_child(r)
		var tween := r.create_tween()
		tween.tween_interval(i * 0.15)
		tween.tween_property(r, "modulate:a", 1.0, 0.1)
		tween.tween_property(r, "position", Vector2(192 + (i % 3 - 1) * 10, 196), 0.4)
		tween.tween_property(r, "position", Vector2(192, 110), 0.6)
		tween.tween_property(r, "modulate:a", 0.0, 0.1)
		tween.tween_callback(func() -> void: AudioManager.sfx(&"record", 0.1))
		tween.tween_callback(r.queue_free)


func _hand_invoice() -> void:
	var invoice := AnimatedSprite2D.new()
	invoice.sprite_frames = SpriteSheets.get_frames(&"invoice")
	invoice.play(&"idle")
	invoice.position = _roberto.position + Vector2(-20, 0)
	invoice.scale = Vector2(2, 2)
	add_child(invoice)
	var tween := invoice.create_tween()
	tween.tween_property(invoice, "position", _client.position + Vector2(14, -8), 1.0).set_trans(Tween.TRANS_SINE)
	AudioManager.sfx(&"throw")


func _finish() -> void:
	if _done:
		return
	_done = true
	if change_scene_when_done:
		SceneLoader.change_scene(Scenes.after_run())


func _at(when: float, key: String, action: Callable) -> void:
	if _time >= when and not _steps_done.get(key, false):
		_steps_done[key] = true
		action.call()


func _sprite(id: StringName, at: Vector2) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = SpriteSheets.get_frames(id)
	sprite.play(&"idle")
	sprite.position = at
	add_child(sprite)
	return sprite


func _label(text: String, at: Vector2, color: Color, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.position = at
	label.size = Vector2(384, font_size)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_color_override(&"font_color", color)
	label.add_theme_font_size_override(&"font_size", font_size)
	add_child(label)
	return label
