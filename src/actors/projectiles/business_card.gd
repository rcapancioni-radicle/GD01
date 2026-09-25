class_name BusinessCard
extends Hitbox
## Radicle business card thrown with every swing. Flies straight, disappears
## on hit, on walls or when its lifetime ends.

var velocity: Vector2 = Vector2.ZERO
## Radicle CRM: steer toward the nearest manager ahead.
var homing: bool = false
## Radicle API (COMMESSA module): the card goes through managers (one hit each).
var pierce: bool = false
var _life: float = 0.5
var _turn_rate: float = 0.0
var _homing_range: float = 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite


func setup(direction: int, stats: PlayerStats) -> void:
	damage = stats.card_damage
	kind = &"card"
	knockback = 0.5
	hit_stop = 0.025
	velocity = Vector2(direction * stats.card_speed, 0.0)
	_life = stats.card_lifetime
	homing = GameManager.has_upgrade(&"crm")
	pierce = GameManager.has_upgrade(&"api")
	if pierce:
		_life *= 1.5
	_turn_rate = stats.card_homing_turn
	_homing_range = stats.card_homing_range


func _ready() -> void:
	# Also monitor the world to stop on walls.
	monitoring = true
	_sprite.sprite_frames = SpriteSheets.get_frames(&"business_card")
	_sprite.play(&"spin")
	body_entered.connect(func(_body: Node2D) -> void: queue_free())
	hit_landed.connect(_on_hit_landed)


func _physics_process(delta: float) -> void:
	if homing:
		_steer(delta)
	position += velocity * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _steer(delta: float) -> void:
	var target := _nearest_enemy()
	if target == null:
		return
	var aim := target.global_position + Vector2(0, -target.sprite_height() * 0.5) - global_position
	var angle := rotate_toward(velocity.angle(), aim.angle(), _turn_rate * delta)
	velocity = Vector2.from_angle(angle) * velocity.length()


## Nearest live manager within range, in front of the card.
func _nearest_enemy() -> Enemy:
	var best: Enemy = null
	var best_distance := _homing_range
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if enemy.health.is_dead():
			continue
		var offset := enemy.global_position - global_position
		if signf(offset.x) != signf(velocity.x):
			continue
		var distance := offset.length()
		if distance < best_distance:
			best = enemy
			best_distance = distance
	return best


func _on_hit_landed(_hurtbox: Area2D) -> void:
	if not pierce:
		queue_free()
