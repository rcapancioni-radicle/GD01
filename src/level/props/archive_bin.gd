class_name ArchiveBin
extends Node2D
## Archive bin overflowing with paper (map 'b'): one hit breaks it in a burst of
## sheets and pops out its contents, like the pots of the coin-ops. Not solid; the
## hurtbox reaches up to the standing swing, so no need to crouch.

## Pickup kinds inside; with `bonus_chance` one more `bonus` is added.
@export var contents: Array[StringName] = [&"budget", &"budget"]
@export var bonus: StringName = &"patch"
@export_range(0.0, 1.0) var bonus_chance: float = 0.25
@export var score: int = 50

var broken: bool = false

var _rng := RandomNumberGenerator.new()

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _health: HealthComponent = $Health
@onready var _hurtbox: Hurtbox = $Hurtbox


func _ready() -> void:
	z_index = -1
	_rng.seed = hash(position)
	_sprite.sprite_frames = SpriteSheets.get_frames(&"archive_bin")
	_sprite.play(&"idle")
	_hurtbox.hurt.connect(_on_hurt)
	_health.died.connect(_on_died)
	Glint.attach(self, Rect2(-6, -15, 12, 10))


func guaranteed_records() -> int:
	return contents.count(&"record")


func _on_hurt(_hitbox: Hitbox, _damage_taken: int) -> void:
	_sprite.play(&"hit")


func _on_died() -> void:
	if broken:
		return
	broken = true
	GameManager.register_hit()
	var gained := GameManager.add_combo_score(score)
	AudioManager.sfx(&"cabinet", 0.15)
	var center := global_position + Vector2(0, -8)
	Fx.paper_burst(self, center, 18)
	Fx.score_popup(self, center + Vector2(0, -10), "%d" % gained)
	var drops := contents.duplicate()
	if _rng.randf() < bonus_chance:
		drops.append(bonus)
	for kind in drops:
		Pickup.spawn(kind, get_parent(), center, _rng)
	_hurtbox.set_deferred(&"monitoring", false)
	queue_free()
