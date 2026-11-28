class_name CommitTerminal
extends Area2D
## Checkpoint. Touching it "commits" the progress: the level respawns the
## client here (ROLLBACK) after losing a life.

signal committed(terminal: CommitTerminal)

const IDLE_LIGHT := Palette.CYAN
const COMMITTED_LIGHT := Palette.RADICLE_RED

var is_committed: bool = false
var _glint: Glint

var _sprite: AnimatedSprite2D
var _light: PointLight2D


func _init() -> void:
	collision_layer = 0
	collision_mask = PhysicsLayers.PLAYER
	monitorable = false


func _ready() -> void:
	add_to_group(&"checkpoints")
	z_index = -1
	_sprite = SpriteSheets.make(&"commit_terminal", &"idle", Vector2(0, -12))
	add_child(_sprite)
	_light = Lights.point(IDLE_LIGHT, 0.5, 18.0)
	_light.position = Vector2(0, -18)
	add_child(_light)
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(16, 24)
	shape.position = Vector2(0, -12)
	add_child(shape)
	body_entered.connect(_on_body_entered)
	_glint = Glint.attach(self, Rect2(-6, -22, 12, 10))


func commit() -> void:
	if is_committed:
		return
	is_committed = true
	_glint.queue_free()
	_sprite.play(&"committed")
	_light.color = COMMITTED_LIGHT
	_light.energy = 1.0
	_light.texture_scale *= 1.6
	Fx.sparks(self, global_position + Vector2(0, -18))
	AudioManager.sfx(&"commit")
	EventBus.checkpoint_committed.emit(name)
	EventBus.banner_requested.emit(tr("BANNER_COMMIT"))
	committed.emit(self)


func _on_body_entered(body: Node2D) -> void:
	if body is Player:
		commit()
