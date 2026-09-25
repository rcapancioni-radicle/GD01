class_name Shockwave
extends Hitbox
## DEPLOY: a wave along the floor. Jump over it.

var speed: float = 180.0
var direction: int = 1
var limit: Rect2

var _bar: ColorRect


func _ready() -> void:
	collision_layer = PhysicsLayers.ENEMY_HITBOX
	collision_mask = 0
	hit_stop = 0.06
	parryable = false        # a wave along the floor: jump it, don't parry it
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(14, 10)
	shape.position = Vector2(0, -5)
	add_child(shape)
	_bar = ColorRect.new()
	_bar.color = Palette.DANGER
	_bar.position = Vector2(-7, -10)
	_bar.size = Vector2(14, 10)
	add_child(_bar)


func _physics_process(delta: float) -> void:
	position.x += speed * direction * delta
	_bar.modulate.a = 0.6 + 0.4 * sin(Time.get_ticks_msec() * 0.03)
	if global_position.x < limit.position.x or global_position.x > limit.end.x:
		queue_free()
