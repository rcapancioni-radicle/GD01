class_name LockedCabinet
extends Area2D
## Locked cabinet: opens with an access badge and pops out its contents.

const BUBBLE_COOLDOWN := 2.0
const OPEN_SCORE := 100

## Pickup kinds inside (records count toward the level's data total).
@export var contents: Array[StringName] = [&"budget", &"budget", &"budget", &"record", &"extension"]

var is_open: bool = false
var _glint: Glint

var _sprite: AnimatedSprite2D
var _bubble_ready_at: float = 0.0
var _rng := RandomNumberGenerator.new()


func _init() -> void:
	collision_layer = 0
	collision_mask = PhysicsLayers.PLAYER
	monitorable = false


func _ready() -> void:
	z_index = -1
	_rng.seed = hash(position)
	_sprite = SpriteSheets.make(&"cabinet", &"closed", Vector2(0, -16))
	add_child(_sprite)
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(24, 32)
	shape.position = Vector2(0, -16)
	add_child(shape)
	body_entered.connect(_on_body_entered)
	_glint = Glint.attach(self, Rect2(-10, -30, 20, 26))


func guaranteed_records() -> int:
	return contents.count(&"record")


func open() -> void:
	if is_open:
		return
	is_open = true
	_glint.queue_free()
	_sprite.play(&"open")
	AudioManager.sfx(&"cabinet")
	GameManager.add_score(OPEN_SCORE)
	Fx.sparks(self, global_position + Vector2(0, -16))
	for kind in contents:
		Pickup.spawn(kind, get_parent(), global_position + Vector2(0, -12), _rng)


func _on_body_entered(body: Node2D) -> void:
	if is_open or not body is Player:
		return
	if GameManager.use_badge():
		open.call_deferred()
	elif Time.get_ticks_msec() / 1000.0 >= _bubble_ready_at:
		_bubble_ready_at = Time.get_ticks_msec() / 1000.0 + BUBBLE_COOLDOWN
		SpeechBubble.show_line(self, tr("BUBBLE_NEED_BADGE"), Vector2(0, -32))
