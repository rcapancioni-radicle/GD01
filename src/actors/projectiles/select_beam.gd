class_name SelectBeam
extends Hitbox
## SELECT * : a beam along the whole row (Radicle DB). Child of the player's
## Facing pivot, so it points where the client looks; hits every manager once.

const HEIGHT := 10.0
const Y := -26.0
const COLOR := Palette.CYAN

var _duration: float = 0.3
var _time: float = 0.0
var _length: float = 200.0
var _ray: ColorRect
var _label: Label


func setup(stats: PlayerStats) -> void:
	damage = stats.select_damage
	kind = &"select"
	_duration = stats.select_duration
	_length = stats.select_length
	hit_stop = 0.05
	knockback = 0.6


func _ready() -> void:
	collision_layer = PhysicsLayers.PLAYER_HITBOX
	collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(_length, HEIGHT)
	shape.position = Vector2(10.0 + _length * 0.5, Y)
	add_child(shape)
	_ray = ColorRect.new()
	_ray.color = COLOR
	_ray.position = Vector2(10.0, Y - 2.0)
	_ray.size = Vector2(_length, 4.0)
	add_child(_ray)
	_label = Label.new()
	_label.text = "SELECT *"
	_label.add_theme_color_override(&"font_color", COLOR)
	_label.position = Vector2(12.0, Y - 14.0)
	add_child(_label)
	activate()


func _physics_process(delta: float) -> void:
	_time += delta
	var k := _time / _duration
	_ray.modulate.a = 1.0 - k
	_ray.size.y = 4.0 if int(_time * 30.0) % 2 == 0 else 2.0
	_label.modulate.a = 1.0 - k * k
	if _time >= _duration:
		queue_free()
