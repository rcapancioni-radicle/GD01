class_name Pickup
extends CharacterBody2D
## Collectible (budget, record, patch). Placed in the map or dropped by enemies:
## dropped ones pop out with a small arc and expire after a while.

const SCENES := {
	&"budget": "res://src/level/pickups/budget.tscn",
	&"record": "res://src/level/pickups/record.tscn",
	&"patch": "res://src/level/pickups/patch.tscn",
	&"badge": "res://src/level/pickups/badge.tscn",
	&"extension": "res://src/level/pickups/extension.tscn",
	&"backup": "res://src/level/pickups/backup.tscn",
}
const GRAVITY := 500.0
const BLINK_BEFORE_EXPIRE := 2.0

@export var kind: StringName = &"budget"
## Budget added (budget) / energy restored (patch) / seconds added (extension).
@export var value: int = 10
@export var score: int = 10
## Seconds before a dropped pickup disappears (0 = never, for placed ones).
@export var lifetime: float = 0.0

var _life_left: float = 0.0
var _collected: bool = false

@onready var _sprite: AnimatedSprite2D = $Sprite
@onready var _collector: Area2D = $Collector


## Drops a pickup with a small pop. Added deferred: it is often called from
## physics callbacks, where creating bodies is not allowed.
static func spawn(kind_id: StringName, parent: Node, at: Vector2, rng: RandomNumberGenerator) -> Pickup:
	var pickup: Pickup = load(SCENES[kind_id]).instantiate()
	pickup.lifetime = 8.0
	pickup.velocity = Vector2(rng.randf_range(-50.0, 50.0), rng.randf_range(-160.0, -110.0))
	pickup.position = (parent as Node2D).to_local(at) if parent is Node2D else at
	parent.add_child.call_deferred(pickup)
	return pickup


func _ready() -> void:
	add_to_group(&"pickups")
	_sprite.sprite_frames = SpriteSheets.get_frames(kind)
	_sprite.play(&"idle")
	_life_left = lifetime
	_collector.body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	velocity.y = minf(velocity.y + GRAVITY * delta, 240.0)
	if is_on_floor():
		velocity.x = move_toward(velocity.x, 0.0, 400.0 * delta)
	move_and_slide()
	if lifetime > 0.0:
		_life_left -= delta
		_sprite.visible = _life_left > BLINK_BEFORE_EXPIRE or int(_life_left * 12.0) % 2 == 0
		if _life_left <= 0.0:
			queue_free()


func _on_body_entered(body: Node2D) -> void:
	if _collected or not body is Player or (body as Player).is_dead():
		return
	_collected = true
	collect(body as Player)
	queue_free()


func collect(player: Player) -> void:
	var gained_score := score
	AudioManager.sfx(&"coin" if kind == &"budget" else kind, 0.03)
	match kind:
		&"budget":
			GameManager.add_budget(value)
		&"record":
			GameManager.collect_record()
		&"patch":
			if player.health.heal(value) == 0:
				gained_score *= 10  # full energy: points instead
		&"badge":
			GameManager.add_badge()
		&"extension":
			EventBus.deadline_extended.emit(float(value))
		&"backup":
			GameManager.add_life()
	GameManager.add_score(gained_score)
	Fx.score_popup(self, global_position + Vector2(0, -8), "+%d" % gained_score, Color("#FFE27A"))
