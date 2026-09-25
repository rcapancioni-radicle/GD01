class_name Store
extends Area2D
## Radicle Store counter in the atrium. Standing in front of it and pressing
## UP opens the StoreUI (the game pauses while shopping).

signal opened

var _player_inside: Player
var _prompt: SpeechBubble
var _was_up: bool = false
var _ui: StoreUI


func _init() -> void:
	collision_layer = 0
	collision_mask = PhysicsLayers.PLAYER
	monitorable = false


func _ready() -> void:
	z_index = -1
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = SpriteSheets.get_frames(&"store_sign")
	sprite.position = Vector2(0, -16)
	add_child(sprite)
	var light := Lights.point(Palette.RADICLE_RED, 0.9, 40.0)
	light.position = Vector2(0, -26)
	add_child(light)
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(40, 32)
	shape.position = Vector2(0, -16)
	add_child(shape)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _physics_process(_delta: float) -> void:
	if _player_inside == null or _ui != null:
		return
	var up := _player_inside.input.wants_up()
	if up and not _was_up and _player_inside.is_on_floor():
		open()
	_was_up = up


func open() -> StoreUI:
	if _ui:
		return _ui
	AudioManager.sfx(&"menu_confirm")
	_ui = StoreUI.new()
	_ui.closed.connect(func() -> void: _ui = null)
	get_tree().root.add_child(_ui)
	opened.emit()
	return _ui


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		_player_inside = body
		_was_up = true  # require a fresh press
		if _prompt == null:
			_prompt = SpeechBubble.show_line(self, tr("STORE_PROMPT"), Vector2(0, -36), 3.0)


func _on_body_exited(body: Node2D) -> void:
	if body == _player_inside:
		_player_inside = null
