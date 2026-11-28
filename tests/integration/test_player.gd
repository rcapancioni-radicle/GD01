extends GutTest
## Player movement and combat against real physics (floor + platform + hazard).

const PLAYER_SCENE := preload("res://src/actors/player/player.tscn")
const FLOOR_Y := 0.0

var world: Node2D
var player: Player
var projectiles: Node2D


func before_each() -> void:
	Juice.enabled = false
	world = Node2D.new()
	add_child_autofree(world)
	world.add_child(_static_box(Rect2(-400, FLOOR_Y, 800, 32), PhysicsLayers.WORLD))
	projectiles = Node2D.new()
	world.add_child(projectiles)
	player = PLAYER_SCENE.instantiate()
	player.use_device_input = false
	player.projectile_parent = projectiles
	world.add_child(player)
	player.global_position = Vector2(0, FLOOR_Y - 1)
	await wait_physics_frames(3)


func after_each() -> void:
	Juice.enabled = true


func _static_box(rect: Rect2, layer: int) -> StaticBody2D:
	var body := StaticBody2D.new()
	body.collision_layer = layer
	body.collision_mask = 0
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = rect.size
	shape.position = rect.size * 0.5
	body.add_child(shape)
	body.position = rect.position
	return body


func _one_way_platform(rect: Rect2) -> StaticBody2D:
	var body := _static_box(rect, PhysicsLayers.PLATFORM)
	(body.get_child(0) as CollisionShape2D).one_way_collision = true
	return body


## Floor-to-platform ladder at x = 0: platform top at y = -64, ladder cells below it.
func _add_ladder_and_platform() -> Ladder:
	world.add_child(_one_way_platform(Rect2(-8, -64, 64, 4)))
	var ladder := Ladder.new()
	world.add_child(ladder)
	ladder.setup(Rect2(-8, -64, 16, 64))
	await wait_physics_frames(2)
	return ladder


func _state() -> StringName:
	return player.state_machine.current_state_name()


## Presses jump once, holds it for `hold_frames`, returns the highest point reached.
func _jump_peak(hold_frames: int) -> float:
	var peak := player.global_position.y
	player.input.jump_pressed = true
	for i in 70:
		player.input.jump_held = i < hold_frames
		await wait_physics_frames(1)
		peak = minf(peak, player.global_position.y)
	return peak


func test_lands_and_idles() -> void:
	player.global_position = Vector2(0, FLOOR_Y - 40)
	await wait_physics_frames(40)
	assert_true(player.is_on_floor())
	assert_eq(_state(), &"Idle")
	assert_almost_eq(player.global_position.y, FLOOR_Y, 1.0)


func test_runs_and_turns() -> void:
	player.input.move = Vector2.RIGHT
	await wait_physics_frames(20)
	assert_eq(_state(), &"Run")
	assert_gt(player.global_position.x, 10.0)
	assert_eq(player.facing, 1)
	player.input.move = Vector2.LEFT
	await wait_physics_frames(2)
	assert_eq(player.facing, -1)
	assert_eq(player.facing_pivot.scale.x, -1.0)


func test_variable_jump_height() -> void:
	var tap := await _jump_peak(2)
	await wait_physics_frames(30)
	var full := await _jump_peak(70)
	assert_lt(full, tap - 15.0, "holding jump goes clearly higher (tap %.1f, full %.1f)" % [tap, full])
	assert_eq(_state(), &"Idle", "lands again")


func test_crouch_lowers_hurtbox() -> void:
	player.input.move = Vector2.DOWN
	await wait_physics_frames(3)
	assert_eq(_state(), &"Crouch")
	assert_true(player.get_node("%HurtStand").disabled)
	assert_false(player.get_node("%HurtCrouch").disabled)
	player.input.move = Vector2.ZERO
	await wait_physics_frames(3)
	assert_eq(_state(), &"Idle")
	assert_false(player.get_node("%HurtStand").disabled)


func test_attack_swings_and_throws_a_card() -> void:
	player.input.attack_pressed = true
	await wait_physics_frames(1)
	assert_eq(_state(), &"Attack")
	await wait_physics_frames(6)
	assert_true(player.melee_hitbox.active, "swing is active mid-attack")
	assert_eq(projectiles.get_child_count(), 1, "card thrown with the swing")
	var card := projectiles.get_child(0) as BusinessCard
	assert_gt(card.velocity.x, 0.0, "card flies where the client faces")
	await wait_physics_frames(20)
	assert_false(player.melee_hitbox.active)
	assert_eq(_state(), &"Idle")


func test_every_swing_throws_a_card() -> void:
	assert_lt(player.stats.card_cooldown, player.stats.attack_duration, "cards never skip a swing")
	player.input.attack_pressed = true
	await wait_physics_frames(18)
	player.input.attack_pressed = true
	await wait_physics_frames(6)
	assert_eq(projectiles.get_child_count(), 2, "two swings in a row, two cards")


func test_hazard_hurts_then_iframes() -> void:
	var hazard := Hitbox.new()
	hazard.collision_layer = PhysicsLayers.ENEMY_HITBOX
	hazard.repeat_hits = true
	var shape := CollisionShape2D.new()
	shape.shape = RectangleShape2D.new()
	(shape.shape as RectangleShape2D).size = Vector2(16, 16)
	hazard.add_child(shape)
	world.add_child(hazard)
	hazard.global_position = player.global_position + Vector2(4, -8)
	await wait_physics_frames(3)
	assert_eq(player.health.current, player.stats.max_health - 1)
	assert_eq(_state(), &"Hurt")
	assert_lt(player.velocity.x, 0.0, "knocked away from the hazard")
	hazard.global_position = player.global_position + Vector2(0, -8)
	await wait_physics_frames(10)
	assert_eq(player.health.current, player.stats.max_health - 1, "i-frames protect")


func test_kill_emits_died_after_delay() -> void:
	watch_signals(player)
	player.kill()
	assert_eq(_state(), &"Dead")
	await wait_physics_frames(int(player.stats.death_delay * 60) + 5)
	assert_signal_emitted(player, "died")
	player.respawn(Vector2(0, FLOOR_Y - 1))
	assert_eq(_state(), &"Idle")
	assert_eq(player.health.current, player.stats.max_health)


func test_climbs_up_and_stands_on_top() -> void:
	var ladder := await _add_ladder_and_platform()
	player.input.move = Vector2.UP
	await wait_physics_frames(3)
	assert_eq(_state(), &"Climb")
	assert_eq(player.global_position.x, ladder.center_x(), "snapped to the ladder")
	await wait_physics_frames(80)
	player.input.move = Vector2.ZERO
	await wait_physics_frames(5)
	assert_eq(_state(), &"Idle")
	assert_almost_eq(player.global_position.y, ladder.top_y(), 1.0)
	assert_true(player.is_on_floor(), "stands on the platform")


func test_climbs_down_from_the_top() -> void:
	var ladder := await _add_ladder_and_platform()
	player.global_position = Vector2(0, ladder.top_y() - 1)
	await wait_physics_frames(5)
	assert_true(player.is_on_floor())
	player.input.move = Vector2.DOWN
	await wait_physics_frames(3)
	assert_eq(_state(), &"Climb")
	await wait_physics_frames(80)
	assert_eq(_state(), &"Crouch", "reached the floor still holding down")
	player.input.move = Vector2.ZERO
	await wait_physics_frames(2)
	assert_eq(_state(), &"Idle")
	assert_almost_eq(player.global_position.y, FLOOR_Y, 1.0)


func test_down_plus_jump_drops_through_platform() -> void:
	world.add_child(_one_way_platform(Rect2(150, -40, 64, 4)))
	player.global_position = Vector2(180, -41)
	await wait_physics_frames(5)
	assert_true(player.is_on_platform())
	player.input.move = Vector2.DOWN
	await wait_physics_frames(2)
	assert_eq(_state(), &"Crouch")
	player.input.jump_pressed = true
	await wait_physics_frames(40)
	player.input.move = Vector2.ZERO
	await wait_physics_frames(3)
	assert_almost_eq(player.global_position.y, FLOOR_Y, 1.0, "fell through to the floor")


func test_jump_from_the_floor_lands_on_a_one_way_platform() -> void:
	world.add_child(_one_way_platform(Rect2(-32, -40, 64, 4)))
	await wait_physics_frames(2)
	await _jump_peak(70)
	assert_almost_eq(player.global_position.y, -40.0, 1.0, "passes through from below, lands on top")
