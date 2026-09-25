class_name BusinessCard
extends Hitbox
## Radicle business card thrown with every swing. Flies straight, disappears
## on hit, on walls or when its lifetime ends.

var velocity: Vector2 = Vector2.ZERO
var _life: float = 0.5

@onready var _sprite: AnimatedSprite2D = $Sprite


func setup(direction: int, stats: PlayerStats) -> void:
	damage = stats.card_damage
	knockback = 0.5
	hit_stop = 0.025
	velocity = Vector2(direction * stats.card_speed, 0.0)
	_life = stats.card_lifetime


func _ready() -> void:
	# Also monitor the world to stop on walls.
	monitoring = true
	_sprite.sprite_frames = SpriteSheets.get_frames(&"business_card")
	_sprite.play(&"spin")
	body_entered.connect(func(_body: Node2D) -> void: queue_free())
	hit_landed.connect(func(_hurtbox: Area2D) -> void: queue_free())


func _physics_process(delta: float) -> void:
	position += velocity * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()
