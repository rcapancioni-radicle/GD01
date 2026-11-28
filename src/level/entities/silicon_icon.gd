class_name SiliconIcon
extends Node2D
## A Silicon Valley icon stuck in an endless meeting (Black Tiger's petrified
## sages). One hit frees it: it shares a line and leaves a reward.

signal freed(icon: SiliconIcon)

@export var data: IconData

var is_frozen: bool = true
var _glint: Glint

var _sprite: AnimatedSprite2D
var _health: HealthComponent
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	z_index = -1
	_rng.seed = hash(data.id)
	_sprite = SpriteSheets.make(data.sprite_id, &"frozen", Vector2(0, -24))
	add_child(_sprite)
	_health = HealthComponent.new()
	_health.max_health = 1
	add_child(_health)
	var hurtbox := Hurtbox.new()
	hurtbox.collision_layer = 0
	hurtbox.collision_mask = PhysicsLayers.PLAYER_HITBOX
	hurtbox.health = _health
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(24, 44)
	shape.position = Vector2(0, -22)
	hurtbox.add_child(shape)
	add_child(hurtbox)
	_health.died.connect(free_icon)
	_glint = Glint.attach(self, Rect2(-10, -44, 20, 36), 1.4)


func guaranteed_records() -> int:
	return data.reward_count if data.reward == &"record" else 0


func free_icon() -> void:
	if not is_frozen:
		return
	is_frozen = false
	_glint.queue_free()
	_sprite.play(&"idle")
	AudioManager.sfx(&"icon")
	Fx.paper_burst(self, global_position + Vector2(0, -24), 10)
	Juice.shake(0.2)
	GameManager.icons_freed += 1
	GameManager.add_score(data.score)
	Fx.score_popup(self, global_position + Vector2(0, -52), "%d" % data.score)
	for i in data.reward_count:
		Pickup.spawn(data.reward, get_parent(), global_position + Vector2(0, -20), _rng)
	EventBus.dialogue_requested.emit(tr(data.name_key), tr(data.tip_key))
	freed.emit(self)
