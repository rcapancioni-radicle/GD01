class_name ClauseBarrier
extends StaticBody2D
## A contract clause: a parchment wall that blocks the client until it is
## torn apart (3 hits). Roberto can't be hurt while clauses stand.

signal broken(barrier: ClauseBarrier)

const HP := 3

var _health: HealthComponent
var _sprite: AnimatedSprite2D
var _flash: HitFlash


func _ready() -> void:
	add_to_group(&"clauses")
	collision_layer = PhysicsLayers.WORLD
	collision_mask = 0
	var body_shape := CollisionShape2D.new()
	body_shape.shape = RectangleShape2D.new()
	(body_shape.shape as RectangleShape2D).size = Vector2(12, 32)
	body_shape.position = Vector2(0, -16)
	add_child(body_shape)
	_sprite = AnimatedSprite2D.new()
	_sprite.sprite_frames = SpriteSheets.get_frames(&"clause")
	_sprite.position = Vector2(0, -16)
	add_child(_sprite)
	_flash = HitFlash.new()
	_sprite.add_child(_flash)
	_health = HealthComponent.new()
	_health.max_health = HP
	add_child(_health)
	var hurtbox := Hurtbox.new()
	hurtbox.collision_layer = 0
	hurtbox.collision_mask = PhysicsLayers.PLAYER_HITBOX
	hurtbox.health = _health
	var hurt_shape := CollisionShape2D.new()
	hurt_shape.shape = RectangleShape2D.new()
	(hurt_shape.shape as RectangleShape2D).size = Vector2(18, 34)
	hurt_shape.position = Vector2(0, -16)
	hurtbox.add_child(hurt_shape)
	add_child(hurtbox)
	hurtbox.hurt.connect(func(_h: Hitbox, _d: int) -> void:
		_flash.flash()
		AudioManager.sfx(&"hit", 0.1))
	_health.died.connect(_break)


func tear() -> void:
	_break()


func _break() -> void:
	Fx.paper_burst(self, global_position + Vector2(0, -16), 14)
	AudioManager.sfx(&"throw")
	broken.emit(self)
	queue_free()
