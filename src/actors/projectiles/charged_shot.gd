class_name ChargedShot
extends Hitbox
## "Proposta irrinunciabile": the shot of a charged swing (R-Type style). A giant
## glowing business card that flies straight through every manager on its way
## (one hit each) and stops only against the walls. Level 2 is bigger and stronger.

var velocity: Vector2 = Vector2.ZERO
var level: int = 1
var _life: float = 1.0


## Builds a shot of `level` (1 or 2) flying in `direction`.
static func make(shot_level: int, direction: int, stats: PlayerStats) -> ChargedShot:
	var shot := ChargedShot.new()
	shot.level = clampi(shot_level, 1, 2)
	shot.kind = &"charged"
	shot.collision_layer = PhysicsLayers.PLAYER_HITBOX
	shot.collision_mask = PhysicsLayers.WORLD
	shot.damage = stats.shot_damage[shot.level - 1]
	shot.knockback = stats.shot_knockback[shot.level - 1]
	shot.hit_stop = 0.05 * shot.level
	shot.velocity = Vector2(direction * stats.shot_speed, 0.0)
	shot._life = stats.shot_lifetime
	var sheet := &"charged_shot_big" if shot.level == 2 else &"charged_shot"
	var sprite := SpriteSheets.make(sheet, &"fly")
	sprite.flip_h = direction < 0
	shot.add_child(sprite)
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(SpriteSheets.frame_size(sheet)) * Vector2(0.8, 0.7)
	shot.add_child(shape)
	return shot


func _ready() -> void:
	monitoring = true
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	position += velocity * delta
	_life -= delta
	if _life <= 0.0:
		queue_free()


func _on_body_entered(_body: Node2D) -> void:
	Fx.sparks(self, global_position)
	queue_free()
