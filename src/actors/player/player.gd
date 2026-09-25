class_name Player
extends CharacterBody2D
## The client (protagonist). Owns movement primitives, timers and components;
## behaviour lives in the states under StateMachine (see states/).
## Frame order: read input -> timers -> active state -> clear one-shot presses.

signal died
signal health_changed(current: int, maximum: int)

const CARD_SCENE := preload("res://src/actors/projectiles/business_card.tscn")
const SELECT_BEAM_SCENE := preload("res://src/actors/projectiles/select_beam.tscn")
const MELEE_Y_STAND := -26.0
const MELEE_Y_CROUCH := -14.0
const BLINK_PERIOD_MS := 60
## Tolerance (px) to decide if the feet are at the top of a ladder.
const LADDER_TOP_EPSILON := 2.0

@export var stats: PlayerStats = preload("res://src/data/player_stats.tres")
## Read keyboard/gamepad. Disable to drive `input` from code (tests, attract demo).
@export var use_device_input: bool = true
## Where thrown projectiles are added (defaults to the parent).
@export var projectile_parent: Node

var input := PlayerInput.new()
var facing: int = 1
## Ladder currently overlapped by the ladder detector (null if none).
var ladder: Ladder = null

var _coyote_left: float = 0.0
var _jump_buffer_left: float = 0.0
var _card_cooldown_left: float = 0.0
var _select_cooldown_left: float = 0.0
var _drop_through_left: float = 0.0
var _on_platform: bool = false
var _slow_factor: float = 1.0
var _slow_left: float = 0.0
var _was_on_floor: bool = true
## Horizontal push applied for one frame (e.g. the Database pulling the client).
var _push: float = 0.0
var _contract_cooldown_left: float = 0.0

@onready var sprite: AnimatedSprite2D = %Sprite
@onready var facing_pivot: Node2D = %Facing
@onready var health: HealthComponent = %Health
@onready var hurtbox: Hurtbox = %Hurtbox
@onready var melee_hitbox: Hitbox = %MeleeHitbox
@onready var card_spawn: Marker2D = %CardSpawn
@onready var state_machine: StateMachine = %StateMachine
@onready var _hurt_stand: CollisionShape2D = %HurtStand
@onready var _hurt_crouch: CollisionShape2D = %HurtCrouch
@onready var _ladder_detector: Area2D = %LadderDetector
@onready var _camera: Camera2D = $Camera
@onready var _flash: HitFlash = %HitFlash


func _ready() -> void:
	add_to_group(&"player")
	sprite.sprite_frames = SpriteSheets.get_frames(GameManager.client_skin)
	health.max_health = stats.max_health
	health.invulnerability_time = stats.invulnerability_time
	health.reset()
	health.health_changed.connect(health_changed.emit)
	hurtbox.hurt.connect(_on_hurt)
	melee_hitbox.damage = stats.melee_damage
	melee_hitbox.hit_stop = stats.melee_hit_stop
	melee_hitbox.deactivate()
	set_crouching(false)
	apply_upgrades()
	health.reset()
	EventBus.upgrade_bought.connect(_on_upgrade_bought)
	hurtbox.blocker = _try_contract_shield


func _physics_process(delta: float) -> void:
	if use_device_input:
		input.read_from_devices()
	_update_timers(delta)
	_update_ladder()
	state_machine.physics_step(delta)
	_update_blink()
	input.clear_presses()


# --- Movement primitives (used by states) ---

func apply_gravity(delta: float) -> void:
	var g := stats.gravity * (stats.fall_gravity_multiplier if velocity.y > 0.0 else 1.0)
	velocity.y = minf(velocity.y + g * delta, stats.max_fall_speed)


## Accelerates toward input direction, or brakes with `friction` when idle.
func move_horizontal(delta: float, accel: float, friction: float) -> void:
	var target := input.move.x * stats.run_speed * _slow_factor
	if absf(input.move.x) > 0.1:
		velocity.x = move_toward(velocity.x, target, accel * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)


func brake(delta: float, friction: float) -> void:
	velocity.x = move_toward(velocity.x, 0.0, friction * delta)


func update_facing() -> void:
	if input.move.x > 0.1:
		set_facing(1)
	elif input.move.x < -0.1:
		set_facing(-1)


func set_facing(direction: int) -> void:
	facing = direction
	facing_pivot.scale.x = facing


## move_and_slide() plus bookkeeping (platform detection, landing dust).
func move() -> void:
	var fall_speed := velocity.y
	var own_x := velocity.x
	velocity.x += _push
	_push = 0.0
	move_and_slide()
	velocity.x = own_x if is_on_wall() == false else 0.0
	if is_on_floor() and not _was_on_floor and fall_speed > 150.0:
		Fx.dust(self, global_position)
		AudioManager.sfx(&"land", 0.1)
	_was_on_floor = is_on_floor()
	_on_platform = false
	if is_on_floor():
		for i in get_slide_collision_count():
			var collision := get_slide_collision(i)
			if collision.get_normal().y < -0.5:
				var layer := PhysicsServer2D.body_get_collision_layer(collision.get_collider_rid())
				_on_platform = _on_platform or (layer & PhysicsLayers.PLATFORM) != 0


func is_on_platform() -> bool:
	return _on_platform


# --- Jump ---

## Starts a jump if one is buffered and allowed (floor or coyote time).
func try_jump() -> bool:
	if _jump_buffer_left <= 0.0 or not (is_on_floor() or _coyote_left > 0.0):
		return false
	start_jump()
	return true


func start_jump(velocity_scale: float = 1.0) -> void:
	if is_on_floor():
		Fx.dust(self, global_position)
	AudioManager.sfx(&"jump", 0.05)
	velocity.y = stats.jump_velocity * velocity_scale
	_coyote_left = 0.0
	_jump_buffer_left = 0.0


func has_coyote() -> bool:
	return _coyote_left > 0.0


## Falls through the one-way platform under the feet ("down + jump").
func drop_through() -> void:
	_drop_through_left = stats.drop_through_time
	_jump_buffer_left = 0.0
	set_platform_collision(false)
	position.y += 1.0


func set_platform_collision(enabled: bool) -> void:
	set_collision_mask_value(PhysicsLayers.PLATFORM_LAYER_NUMBER, enabled)


# --- Ladder ---

func can_climb_up() -> bool:
	return ladder != null and global_position.y > ladder.top_y() + LADDER_TOP_EPSILON


func can_climb_down() -> bool:
	return ladder != null and global_position.y <= ladder.top_y() + LADDER_TOP_EPSILON


func snap_to_ladder() -> void:
	if ladder:
		global_position.x = ladder.center_x()


# --- Attack ---

func can_throw_card() -> bool:
	return _card_cooldown_left <= 0.0


func throw_card() -> void:
	var card: BusinessCard = CARD_SCENE.instantiate()
	card.setup(facing, stats)
	var parent := projectile_parent if projectile_parent else get_parent()
	parent.add_child(card)
	card.global_position = card_spawn.global_position
	_card_cooldown_left = stats.card_cooldown
	AudioManager.sfx(&"card", 0.05)


# --- SELECT (Radicle DB) ---

func has_select() -> bool:
	return GameManager.has_upgrade(&"db")


func can_select() -> bool:
	return has_select() and _select_cooldown_left <= 0.0


## 0..1, 1 = ready (for the HUD).
func select_readiness() -> float:
	return 1.0 - clampf(_select_cooldown_left / stats.select_cooldown, 0.0, 1.0)


func fire_select() -> void:
	var beam: SelectBeam = SELECT_BEAM_SCENE.instantiate()
	beam.setup(stats)
	facing_pivot.add_child(beam)
	_select_cooldown_left = stats.select_cooldown
	AudioManager.sfx(&"select_beam")


# --- Upgrades ---

## Applies the store upgrades of this run (ERP damage, Firewall max energy).
func apply_upgrades() -> void:
	melee_hitbox.damage = stats.melee_damage + GameManager.upgrade_count(&"erp")
	health.max_health = stats.max_health + GameManager.upgrade_count(&"firewall")


func _on_upgrade_bought(id: StringName) -> void:
	apply_upgrades()
	match id:
		&"firewall":
			health.heal(1)
		&"patch":
			health.heal(health.max_health)
	health.health_changed.emit(health.current, health.max_health)


## Crouching lowers the hurtbox (dodge high projectiles) and the melee swing.
func set_crouching(crouching: bool) -> void:
	_hurt_stand.set_deferred(&"disabled", crouching)
	_hurt_crouch.set_deferred(&"disabled", not crouching)
	melee_hitbox.position.y = MELEE_Y_CROUCH if crouching else MELEE_Y_STAND


# --- Status ---

## Pushes the client horizontally this frame (px/s); call every frame to keep pushing.
func push(speed_x: float) -> void:
	_push += speed_x


# --- "Contratto firmato" shield ---

func has_contract_shield() -> bool:
	return GameManager.has_upgrade(&"contract")


func contract_ready() -> bool:
	return has_contract_shield() and _contract_cooldown_left <= 0.0


func _try_contract_shield(_hitbox: Hitbox) -> bool:
	if not contract_ready() or is_dead():
		return false
	_contract_cooldown_left = stats.contract_recharge
	health.grant_iframes(0.5)
	_flash.flash(Color("#5CE08A"))
	Fx.sparks(self, global_position + Vector2(0, -24))
	AudioManager.sfx(&"commit")
	return true

## Slows the client (e.g. the Micromanager's "got a minute?"). Longest wins.
func apply_slow(factor: float, seconds: float) -> void:
	_slow_factor = minf(_slow_factor, factor) if _slow_left > 0.0 else factor
	_slow_left = maxf(_slow_left, seconds)


func is_slowed() -> bool:
	return _slow_left > 0.0


# --- Health ---

func is_dead() -> bool:
	return health.is_dead()


## Instant death (kill plane, crushing...).
func kill() -> void:
	if is_dead():
		return
	health.kill()
	state_machine.transition_to(&"Dead")


func respawn(at: Vector2) -> void:
	global_position = at
	velocity = Vector2.ZERO
	set_facing(1)
	health.reset()
	_slow_left = 0.0
	_slow_factor = 1.0
	health.grant_iframes(stats.invulnerability_time * 1.5)
	state_machine.transition_to(&"Idle")
	_camera.reset_smoothing()


func play_animation(animation: StringName) -> void:
	if sprite.animation != animation or not sprite.is_playing():
		sprite.play(animation)


# --- Internals ---

func _update_timers(delta: float) -> void:
	_coyote_left = stats.coyote_time if is_on_floor() else maxf(_coyote_left - delta, 0.0)
	_jump_buffer_left = stats.jump_buffer_time if input.jump_pressed else maxf(_jump_buffer_left - delta, 0.0)
	_card_cooldown_left = maxf(_card_cooldown_left - delta, 0.0)
	_select_cooldown_left = maxf(_select_cooldown_left - delta, 0.0)
	_contract_cooldown_left = maxf(_contract_cooldown_left - delta, 0.0)
	if _slow_left > 0.0:
		_slow_left -= delta
		if _slow_left <= 0.0:
			_slow_factor = 1.0
	if _drop_through_left > 0.0:
		_drop_through_left -= delta
		if _drop_through_left <= 0.0 and state_machine.current_state_name() != &"Climb":
			set_platform_collision(true)


func _update_ladder() -> void:
	ladder = null
	for area in _ladder_detector.get_overlapping_areas():
		if area is Ladder:
			ladder = area
			return


func _update_blink() -> void:
	var blinking := health.has_iframes() and state_machine.current_state_name() != &"Hurt"
	sprite.visible = not blinking or (Time.get_ticks_msec() / BLINK_PERIOD_MS) % 2 == 0
	# Slowed: a cold tint, so the player understands why they're sluggish.
	sprite.self_modulate = Color(0.7, 0.8, 1.0) if is_slowed() else Color.WHITE


func _on_hurt(hitbox: Hitbox, damage_taken: int) -> void:
	if damage_taken <= 0:
		return
	_flash.flash()
	GameManager.break_combo()
	AudioManager.sfx(&"hurt")
	Juice.hit_stop(maxf(stats.hurt_hit_stop, hitbox.hit_stop))
	Juice.shake(stats.hurt_shake)
	if hitbox.slow_time > 0.0:
		apply_slow(hitbox.slow_factor, hitbox.slow_time)
	if hitbox.steal_budget > 0:
		var lost := GameManager.lose_budget(hitbox.steal_budget)
		if lost > 0:
			Fx.score_popup(self, global_position + Vector2(0, -52), "-%d" % lost, Color("#FF9A3C"))
	var direction := signf(global_position.x - hitbox.global_position.x)
	if direction == 0.0:
		direction = -facing
	var next := &"Dead" if health.is_dead() else &"Hurt"
	state_machine.transition_to(next, {"direction": direction, "strength": hitbox.knockback})
