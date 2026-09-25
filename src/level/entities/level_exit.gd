class_name LevelExit
extends Area2D
## The elevator at the end of zone A: reaching it completes the level.

signal reached

var _done: bool = false


func _init() -> void:
	collision_layer = 0
	collision_mask = PhysicsLayers.PLAYER
	monitorable = false


func _ready() -> void:
	z_index = -1
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = SpriteSheets.get_frames(&"elevator")
	sprite.position = Vector2(0, -24)
	add_child(sprite)
	var light := Lights.point(Color("#5CE08A"), 0.8, 20.0)
	light.position = Vector2(0, -46)
	add_child(light)
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(20, 40)
	shape.position = Vector2(0, -20)
	add_child(shape)
	body_entered.connect(_on_body_entered)


## Hidden and inactive until enabled (e.g. after the boss of the floor).
func set_enabled(enabled: bool) -> void:
	visible = enabled
	set_deferred(&"monitoring", enabled)
	if enabled:
		Fx.sparks(self, global_position + Vector2(0, -24))


func _on_body_entered(body: Node2D) -> void:
	if _done or not body is Player:
		return
	_done = true
	reached.emit.call_deferred()
