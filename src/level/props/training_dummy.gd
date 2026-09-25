extends Node2D
## Cardboard manager cut-out for testing attacks. Flashes when hit, falls over
## at zero health and stands back up after `recover_time`.

@export var score_per_hit: int = 10
@export var recover_time: float = 2.0

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _health: HealthComponent = $Health
@onready var _hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	_sprite.sprite_frames = SpriteSheets.get_frames(&"training_dummy")
	_sprite.play(&"idle")
	_hurtbox.hurt.connect(_on_hurt)
	_health.died.connect(_on_died)


func _on_hurt(_hitbox: Hitbox, damage_taken: int) -> void:
	GameManager.register_hit()
	GameManager.add_combo_score(score_per_hit * damage_taken)
	_sprite.play(&"hit")
	var tween := create_tween()
	tween.tween_property(_sprite, "position:x", 2.0, 0.03)
	tween.tween_property(_sprite, "position:x", -2.0, 0.03)
	tween.tween_property(_sprite, "position:x", 0.0, 0.03)
	tween.tween_callback(_sprite.play.bind(&"idle"))


func _on_died() -> void:
	var tween := create_tween()
	tween.tween_property(self, "rotation_degrees", 90.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tween.tween_interval(recover_time)
	tween.tween_property(self, "rotation_degrees", 0.0, 0.3)
	tween.tween_callback(_health.reset)
