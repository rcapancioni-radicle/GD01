class_name Enemy
extends CharacterBody2D
## Base for all managers. Owns components and helpers; behaviour lives in the
## states under StateMachine. Defeated managers are not killed: they are
## "out of the meeting" and vanish in a burst of paper.

signal defeated(enemy: Enemy)

const GRAVITY := 900.0
const MAX_FALL := 320.0
const DEFEAT_HIT_STOP := 0.08
const DEFEAT_SHAKE := 0.25
## Vertical band (px) in which the player counts as "on the same floor".
const SAME_FLOOR_BAND := 40.0
## Extra knockback when the weak spot is hit.
const WEAK_KNOCKBACK := 1.5

@export var data: EnemyData
## Initial facing: -1 left, 1 right.
@export var start_facing: int = -1
## Set by spawners: repeated enemies must not add records beyond the level total.
@export var suppress_record_drops: bool = false

var facing: int = -1
var spawn_position: Vector2
var rng := RandomNumberGenerator.new()

var _player: Player
## The last hit accepted by the hurtbox matched `data.weakness`.
var _weak_hit: bool = false

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var facing_pivot: Node2D = %Facing
@onready var health: HealthComponent = %Health
@onready var hurtbox: Hurtbox = %Hurtbox
@onready var contact_hitbox: Hitbox = %ContactHitbox
@onready var state_machine: StateMachine = %StateMachine
@onready var flash: HitFlash = %HitFlash
@onready var _wall_ray: RayCast2D = get_node_or_null("%WallRay")
@onready var _floor_ray: RayCast2D = get_node_or_null("%FloorRay")


func _ready() -> void:
	add_to_group(&"enemies")
	spawn_position = global_position
	rng.seed = hash(global_position)
	sprite.sprite_frames = SpriteSheets.get_frames(data.sprite_id)
	sprite.light_mask = 0   # the room lights (additive) would wash out the skin
	health.max_health = data.max_health + GameManager.enemy_health_bonus()
	health.reset()
	contact_hitbox.damage = data.contact_damage
	contact_hitbox.repeat_hits = true
	hurtbox.damage_modifier = damage_for
	hurtbox.hurt.connect(_on_hurt)
	health.died.connect(_on_died)
	set_facing(start_facing)


# --- Player awareness ---

func player() -> Player:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as Player
	return _player


func has_live_player() -> bool:
	var p := player()
	return p != null and not p.is_dead()


func vector_to_player() -> Vector2:
	var p := player()
	return p.global_position - global_position if p else Vector2.INF


func direction_to_player() -> int:
	return 1 if vector_to_player().x >= 0.0 else -1


## Player within `range_px` horizontally and roughly on the same floor.
func player_in_range(range_px: float) -> bool:
	if not has_live_player():
		return false
	var v := vector_to_player()
	return absf(v.x) <= range_px and absf(v.y) <= SAME_FLOOR_BAND


# --- Movement ---

func set_facing(direction: int) -> void:
	facing = 1 if direction >= 0 else -1
	facing_pivot.scale.x = facing


func face_player() -> void:
	set_facing(direction_to_player())


func apply_gravity(delta: float) -> void:
	if not data.flying:
		velocity.y = minf(velocity.y + GRAVITY * delta, MAX_FALL)


func walk(speed: float) -> void:
	velocity.x = facing * speed


func brake(delta: float, friction: float = 600.0) -> void:
	velocity.x = move_toward(velocity.x, 0.0, friction * delta)


## True if walking forward would hit a wall or step off a ledge.
func blocked_ahead() -> bool:
	if _wall_ray and _wall_ray.is_colliding():
		return true
	return _floor_ray != null and is_on_floor() and not _floor_ray.is_colliding()


## Lines already said in this level (Level clears it): each joke is told once.
static var said_lines: Dictionary[String, bool] = {}


## Shows a line above the manager (or partner), the first time only and never over
## another bubble. Play-tested: repeated bubbles "confuse and annoy".
func say(key: String) -> void:
	if key == "" or said_lines.has(key):
		return
	if not get_tree().get_nodes_in_group(&"speech_bubbles").is_empty():
		return
	said_lines[key] = true
	SpeechBubble.show_line(self, tr(key), Vector2(0, -sprite_height()))


func sprite_height() -> float:
	return SpriteSheets.frame_size(data.sprite_id).y


func play_animation(animation: StringName) -> void:
	if sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)


# --- Combat ---

## Damage a hit deals to this manager: doubled on the weak spot (Radicle module).
func damage_for(hitbox: Hitbox) -> int:
	_weak_hit = data.weakness != &"" and hitbox.kind == data.weakness
	return hitbox.damage * (data.weakness_multiplier if _weak_hit else 1)


## Parried by the client ("obiezione gestita"): a long stagger, no damage.
## Bosses (no Hurt state) only flash.
func stagger(direction: float, strength: float) -> void:
	flash.flash(Palette.CYAN)
	if not health.is_dead() and state_machine.has_node(^"Hurt"):
		state_machine.transition_to(&"Hurt", {"direction": direction, "strength": strength})


# --- Defeat ---

## Called by the Out state when its animation ends.
func finish_defeat() -> void:
	var center := global_position + Vector2(0, -sprite_height() * 0.5)
	var gained := GameManager.add_combo_score(data.score)
	var multiplier := gained / maxi(data.score, 1)
	Fx.paper_burst(self, center, 18)
	Fx.score_popup(self, center + Vector2(0, -12), "%d" % gained + (" x%d" % multiplier if multiplier > 1 else ""))
	Juice.shake(DEFEAT_SHAKE)
	AudioManager.sfx(&"enemy_out", 0.05)
	var parent := get_parent()
	for kind in data.roll_drops(rng):
		if kind == &"record" and suppress_record_drops:
			continue
		Pickup.spawn(kind, parent, global_position + Vector2(0, -8), rng)
	defeated.emit(self)
	queue_free()


func _on_hurt(hitbox: Hitbox, damage_taken: int) -> void:
	if damage_taken <= 0:
		return
	flash.flash()
	GameManager.register_hit()
	AudioManager.sfx(&"hit", 0.1)
	Fx.paper_burst(self, hitbox.global_position, 5)
	var knockback := hitbox.knockback
	if _weak_hit:
		knockback *= WEAK_KNOCKBACK
		Fx.score_popup(self, global_position + Vector2(0, -sprite_height() - 4), tr("POPUP_WEAK"), Palette.GOLD)
	Juice.hit_stop(DEFEAT_HIT_STOP if health.is_dead() else hitbox.hit_stop)
	if not health.is_dead():
		var direction := signf(global_position.x - hitbox.global_position.x)
		state_machine.transition_to(&"Hurt", {"direction": direction if direction != 0.0 else -facing,
				"strength": knockback})


func _on_died() -> void:
	state_machine.transition_to(&"Out")
