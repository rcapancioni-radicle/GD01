extends GutTest
## Combat depth: dash, charged swing, parry ("obiezione gestita"), weak spots.

const PLAYER_SCENE := preload("res://src/actors/player/player.tscn")
const MICRO := preload("res://src/actors/enemies/micromanager/micromanager.tscn")

var world: Node2D
var player: Player


func before_each() -> void:
	Juice.enabled = false
	GameManager.reset_run()
	world = Node2D.new()
	add_child_autofree(world)
	world.add_child(_box(Rect2(-600, 0, 1200, 32)))
	player = PLAYER_SCENE.instantiate()
	player.use_device_input = false
	player.projectile_parent = world
	world.add_child(player)
	player.global_position = Vector2(0, -1)
	await wait_physics_frames(3)


func after_each() -> void:
	Juice.enabled = true


func _box(rect: Rect2) -> StaticBody2D:
	var body := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = rect.size
	shape.position = rect.size * 0.5
	body.add_child(shape)
	body.position = rect.position
	return body


func _state() -> StringName:
	return player.state_machine.current_state_name()


func _micromanager(at: Vector2) -> Enemy:
	var enemy: Enemy = MICRO.instantiate()
	enemy.position = at
	world.add_child(enemy)
	return enemy


func _enemy_hit(damage: int = 1) -> Hitbox:
	var hit := Hitbox.new()
	hit.damage = damage
	world.add_child(hit)
	return hit


# --- Dash ---

func test_dash_button_bursts_forward_with_iframes() -> void:
	var start_x := player.global_position.x
	player.input.dash_pressed = true
	await wait_physics_frames(2)
	assert_eq(_state(), &"Dash")
	assert_true(player.health.has_iframes(), "invulnerable while dashing")
	await wait_physics_frames(8)
	assert_gt(player.global_position.x - start_x, 30.0, "much faster than running")
	await wait_physics_frames(10)
	assert_ne(_state(), &"Dash", "the dash is short")


func test_double_tap_dashes() -> void:
	player.double_tap_enabled = true   # on with the touch controls (no dash button there)
	player.input.move = Vector2.RIGHT
	await wait_physics_frames(2)
	player.input.move = Vector2.ZERO
	await wait_physics_frames(3)
	player.input.move = Vector2.RIGHT
	await wait_physics_frames(2)
	assert_eq(_state(), &"Dash")


func test_double_tap_is_off_without_touch_controls() -> void:
	player.double_tap_enabled = TouchControls.should_show() or player.stats.double_tap_on_keys
	assert_false(player.double_tap_enabled, "headless: no touchscreen, keys have a dash button")
	player.input.move = Vector2.RIGHT
	await wait_physics_frames(2)
	player.input.move = Vector2.ZERO
	await wait_physics_frames(3)
	player.input.move = Vector2.RIGHT
	await wait_physics_frames(2)
	assert_eq(_state(), &"Run", "two quick taps just walk")


func test_slow_second_tap_does_not_dash() -> void:
	player.double_tap_enabled = true
	player.input.move = Vector2.RIGHT
	await wait_physics_frames(2)
	player.input.move = Vector2.ZERO
	await wait_physics_frames(30)
	player.input.move = Vector2.RIGHT
	await wait_physics_frames(2)
	assert_eq(_state(), &"Run")


func test_one_air_dash_per_jump() -> void:
	player.input.jump_pressed = true
	player.input.jump_held = true
	await wait_physics_frames(6)
	player.input.dash_pressed = true
	await wait_physics_frames(2)
	assert_eq(_state(), &"Dash", "dash in the air")
	await wait_physics_frames(_frames(player.stats.dash_time) + 2)
	assert_false(player.is_on_floor())
	player.input.dash_pressed = true
	await wait_physics_frames(2)
	assert_ne(_state(), &"Dash", "only one per jump")


# --- Charged swing ---

func _frames(seconds: float) -> int:
	return ceili(seconds * Engine.physics_ticks_per_second)


func test_holding_attack_charges_a_stronger_swing() -> void:
	var stats := player.stats
	player.input.attack_pressed = true
	player.input.attack_held = true
	await wait_physics_frames(_frames(stats.attack_duration) + 2)
	assert_eq(_state(), &"Charge", "held after the swing: charging")
	await wait_physics_frames(_frames(stats.charge_time) + 2)
	player.input.attack_held = false
	await wait_physics_frames(2)
	assert_eq(_state(), &"Attack")
	assert_eq(player.melee_hitbox.kind, &"charged")
	assert_eq(player.melee_hitbox.damage, stats.charged_damage)
	var shots := world.get_children().filter(func(n: Node) -> bool: return n is ChargedShot)
	assert_eq(shots.size(), 1, "a charged swing fires the proposta irrinunciabile")
	assert_eq((shots[0] as ChargedShot).level, 1)
	assert_eq((shots[0] as ChargedShot).damage, stats.shot_damage[0])
	await wait_physics_frames(_frames(stats.charged_duration))
	assert_eq(player.melee_hitbox.kind, &"melee", "back to the normal swing")


func test_full_charge_fires_the_big_shot_through_managers() -> void:
	var stats := player.stats
	var first := _micromanager(Vector2(90, -1))
	var second := _micromanager(Vector2(140, -1))
	player.input.attack_pressed = true
	player.input.attack_held = true
	await wait_physics_frames(_frames(stats.attack_duration + stats.charge_full_time) + 4)
	player.input.attack_held = false
	await wait_physics_frames(40)
	for enemy in [first, second]:
		assert_true(not is_instance_valid(enemy) or enemy.health.is_dead(),
				"level 2 (8 x2 on the weak spot) goes through both Micromanagers")


func test_the_client_walks_while_charging() -> void:
	player.input.attack_pressed = true
	player.input.attack_held = true
	await wait_physics_frames(_frames(player.stats.attack_duration) + 2)
	var x := player.global_position.x
	player.input.move = Vector2.RIGHT
	await wait_physics_frames(20)
	assert_eq(_state(), &"Charge")
	assert_gt(player.global_position.x - x, 10.0, "charging does not root the client")


func test_early_release_is_not_charged() -> void:
	player.input.attack_pressed = true
	player.input.attack_held = true
	await wait_physics_frames(_frames(player.stats.attack_duration) + 4)
	assert_eq(_state(), &"Charge")
	player.input.attack_held = false
	await wait_physics_frames(2)
	assert_eq(_state(), &"Idle")


# --- Parry ---

func test_swing_on_time_parries_and_staggers_the_manager() -> void:
	var enemy := _micromanager(Vector2(20, -1))
	await wait_physics_frames(2)
	watch_signals(player)
	var hp := player.health.current
	player.input.attack_pressed = true
	await wait_physics_frames(2)
	player.hurtbox.receive(enemy.contact_hitbox)
	assert_eq(player.health.current, hp, "no damage")
	assert_signal_emitted(player, "parried")
	assert_eq(enemy.state_machine.current_state_name(), &"Hurt", "the manager staggers")
	assert_eq(enemy.health.current, enemy.data.max_health, "a parry deals no damage")
	assert_gt(GameManager.score, 0, "a few points")


func test_late_swing_does_not_parry() -> void:
	var hp := player.health.current
	player.input.attack_pressed = true
	await wait_physics_frames(_frames(player.stats.parry_window) + 3)
	player.hurtbox.receive(_enemy_hit())
	assert_eq(player.health.current, hp - 1)


func test_mashing_attack_does_not_parry() -> void:
	var stats := player.stats
	player.input.attack_pressed = true
	await wait_physics_frames(_frames(stats.attack_duration) + 1)
	player.input.attack_pressed = true                   # straight into the next swing
	await wait_physics_frames(2)
	assert_false(player.is_parrying(), "no window on a swing right after another")
	var hp := player.health.current
	player.hurtbox.receive(_enemy_hit())
	assert_eq(player.health.current, hp - 1)
	await wait_physics_frames(_frames(stats.attack_duration + stats.parry_rest) + 2)
	player.input.attack_pressed = true                   # after a pause: a timed parry again
	await wait_physics_frames(2)
	assert_true(player.is_parrying())


func test_hazards_cannot_be_parried() -> void:
	var hp := player.health.current
	var hazard := _enemy_hit()
	hazard.parryable = false
	player.input.attack_pressed = true
	await wait_physics_frames(2)
	player.hurtbox.receive(hazard)
	assert_eq(player.health.current, hp - 1)


func test_parried_projectile_vanishes() -> void:
	var shot := BossProjectile.make("GET")
	world.add_child(shot)
	shot.global_position = Vector2(200, -200)
	player.input.attack_pressed = true
	await wait_physics_frames(2)
	var hp := player.health.current
	player.hurtbox.receive(shot)
	await wait_physics_frames(2)
	assert_eq(player.health.current, hp)
	assert_false(is_instance_valid(shot), "the projectile is gone")


# --- Weak spots ---

func test_weak_spot_doubles_the_damage() -> void:
	player.global_position = Vector2(-500, -1)
	var enemy := _micromanager(Vector2(60, -1))
	await wait_physics_frames(2)
	var hp := enemy.health.current
	var normal := _enemy_hit(1)
	normal.kind = &"melee"
	enemy.hurtbox.receive(normal)
	assert_eq(enemy.health.current, hp - 1)
	enemy.health.grant_iframes(0.0)
	await wait_physics_frames(20)
	var charged := _enemy_hit(1)
	charged.kind = &"charged"
	enemy.hurtbox.receive(charged)
	assert_eq(enemy.health.current, hp - 1 - enemy.data.weakness_multiplier, "the Micromanager fears the charged swing")


func test_every_manager_has_a_module_weakness() -> void:
	for id in ["micromanager", "micromanager_f", "micromanager_senior", "excel_keeper", "excel_keeper_f",
			"manager_in_call", "manager_in_call_f"]:
		var data := load("res://src/data/enemies/%s.tres" % id) as EnemyData
		assert_has([&"charged", &"select", &"card"], data.weakness, "%s has a weak spot" % id)
