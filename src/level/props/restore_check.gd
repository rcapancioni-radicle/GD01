class_name RestoreCheck
extends Area2D
## "Verify the restore" (map 'V', MIGRAZIONE): a terminal the client must stand at for
## a couple of seconds while a bar fills. It costs time against the deadline and pays
## at the end: the one real choice of the quick migration (fast cutover or safe one).

signal verified

## Seconds of standing at the terminal.
@export var seconds: float = 2.0

var progress: float = 0.0
var done: bool = false
var _inside: bool = false
var _sprite: AnimatedSprite2D


func _init() -> void:
	collision_layer = 0
	collision_mask = PhysicsLayers.PLAYER
	monitorable = false


func _ready() -> void:
	z_index = -1
	_sprite = SpriteSheets.make(&"commit_terminal", &"idle", Vector2(0, -12))
	add_child(_sprite)
	var light := Lights.point(Palette.GOLD, 0.6, 22.0)
	light.position = Vector2(0, -18)
	add_child(light)
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(28, 28)
	shape.position = Vector2(0, -14)
	add_child(shape)
	body_entered.connect(func(body: Node2D) -> void: _inside = _inside or body is Player)
	body_exited.connect(func(body: Node2D) -> void: _inside = _inside and not body is Player)
	Glint.attach(self, Rect2(-6, -22, 12, 10), 1.2)


func _physics_process(delta: float) -> void:
	if done:
		return
	if _inside:
		step(delta)
	queue_redraw()


## Advances the check (exposed for tests).
func step(delta: float) -> void:
	progress = minf(progress + delta / seconds, 1.0)
	if progress >= 1.0 and not done:
		done = true
		AudioManager.sfx(&"commit")
		Fx.sparks(self, global_position + Vector2(0, -24))
		for child in get_children():
			if child is Glint:
				child.queue_free()
		verified.emit()


func _draw() -> void:
	if done:
		return
	# The bar over the terminal: empty frame until the client steps in.
	var bar := Rect2(-12, -36, 24, 4)
	draw_rect(bar.grow(1), Palette.INK)
	draw_rect(bar, Color(0.2, 0.2, 0.25))
	draw_rect(Rect2(bar.position, Vector2(bar.size.x * progress, bar.size.y)), Palette.GOLD)
