class_name ExcelSheet
extends Hitbox
## Spreadsheet thrown by the Excel Keeper (a punch card from the Legacy keeper):
## arcs with gravity, breaks on walls.

const GRAVITY := 380.0
const LIFETIME := 3.0

var velocity: Vector2 = Vector2.ZERO
## Sprite sheet id (set before entering the tree).
var sprite_id: StringName = &"excel_sheet"
var _life: float = LIFETIME

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	monitoring = true
	_sprite.sprite_frames = SpriteSheets.get_frames(sprite_id)
	_sprite.play(&"spin")
	body_entered.connect(_on_body_entered)
	hit_landed.connect(func(_hurtbox: Area2D) -> void: queue_free())


func _physics_process(delta: float) -> void:
	delta *= GameManager.enemy_projectile_time_scale()   # slower on touch, same arc
	velocity.y += GRAVITY * delta
	position += velocity * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _on_body_entered(_body: Node2D) -> void:
	Fx.paper_burst(self, global_position, 4)
	queue_free()
