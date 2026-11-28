class_name BossProjectile
extends Hitbox
## Generic boss projectile: straight, arcing (gravity) or boomerang (GET).
## Drawn as a sprite (quote, invoice, package) or as a text token ("GET").

signal landed(projectile: BossProjectile)

var velocity: Vector2 = Vector2.ZERO
var fall_gravity: float = 0.0
var lifetime: float = 4.0
## Boomerang: after `return_after` seconds it flies back to where it started.
var return_after: float = -1.0
## Destroyed when touching the world (walls/floor).
var breaks_on_world: bool = true
## Radians per second toward the client (0 = straight). Upselling modules home in.
var homing_turn: float = 0.0

var _origin: Vector2
var _time: float = 0.0
var _returning: bool = false


## Factory. `look` is a sprite id (sprites.json) or a text token like "GET".
static func make(look: String, token_color: Color = Palette.CYAN) -> BossProjectile:
	var p := BossProjectile.new()
	p.collision_layer = PhysicsLayers.ENEMY_HITBOX
	p.collision_mask = PhysicsLayers.WORLD
	p.hit_stop = 0.05
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	p.add_child(shape)
	if SpriteSheets.has_sheet(StringName(look)):
		var sprite := SpriteSheets.make(StringName(look), &"idle")
		p.add_child(sprite)
		(shape.shape as RectangleShape2D).size = Vector2(SpriteSheets.frame_size(StringName(look))) * 0.8
	else:
		var label := Label.new()
		label.text = look
		label.add_theme_color_override(&"font_color", Palette.INK)
		var style := StyleBoxFlat.new()
		style.bg_color = token_color
		style.set_content_margin_all(1)
		label.add_theme_stylebox_override(&"normal", style)
		label.position = Vector2(-look.length() * 4 - 1, -5)
		p.add_child(label)
		(shape.shape as RectangleShape2D).size = Vector2(look.length() * 8, 8)
	return p


func _ready() -> void:
	monitoring = true
	_origin = global_position
	body_entered.connect(_on_body_entered)
	hit_landed.connect(func(_h: Area2D) -> void: queue_free())


func _physics_process(delta: float) -> void:
	delta *= GameManager.enemy_projectile_time_scale()   # slower on touch, same path
	_time += delta
	if return_after >= 0.0 and _time >= return_after and not _returning:
		_returning = true
	if _returning:
		var back := _origin - global_position
		if back.length() < 6.0:
			queue_free()
			return
		velocity = back.normalized() * velocity.length()
	else:
		velocity.y += fall_gravity * delta
		if homing_turn > 0.0:
			_steer(delta)
	position += velocity * delta
	if _time >= lifetime:
		queue_free()


func _steer(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or player.is_dead():
		return
	var aim := player.global_position + Vector2(0, -24) - global_position
	velocity = Vector2.from_angle(rotate_toward(velocity.angle(), aim.angle(), homing_turn * delta)) * velocity.length()


func _on_body_entered(_body: Node2D) -> void:
	if not breaks_on_world:
		return
	landed.emit(self)
	Fx.sparks(self, global_position)
	queue_free()
