extends GutTest
## Enemy behaviours against real physics, with the player as the target.

const PLAYER_SCENE := preload("res://src/actors/player/player.tscn")
const MICRO := preload("res://src/actors/enemies/micromanager/micromanager.tscn")
const CALL := preload("res://src/actors/enemies/manager_in_call/manager_in_call.tscn")
const EXCEL := preload("res://src/actors/enemies/excel_keeper/excel_keeper.tscn")
const BUDGET := preload("res://src/level/pickups/budget.tscn")
const PATCH := preload("res://src/level/pickups/patch.tscn")

var world: Node2D
var player: Player


func before_each() -> void:
	Enemy.said_lines.clear()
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


func _spawn(scene: PackedScene, at: Vector2) -> Node2D:
	var node: Node2D = scene.instantiate()
	node.position = at
	world.add_child(node)
	return node


func _state(enemy: Enemy) -> StringName:
	return enemy.state_machine.current_state_name()


func test_micromanager_turns_at_walls() -> void:
	player.global_position = Vector2(-500, -1)  # far away
	world.add_child(_box(Rect2(120, -64, 16, 64)))
	var enemy: Enemy = _spawn(MICRO, Vector2(80, -1))
	enemy.set_facing(1)
	await wait_physics_frames(120)
	assert_eq(_state(enemy), &"Patrol")
	assert_eq(enemy.facing, -1, "turned around at the wall")


func test_micromanager_chases_grabs_and_slows() -> void:
	var enemy: Enemy = _spawn(MICRO, Vector2(90, -1))
	await wait_physics_frames(20)
	assert_eq(_state(enemy), &"Chase")
	var hp := player.health.current
	var bubble_text := ""
	for i in 180:
		await wait_physics_frames(1)
		for child in enemy.get_children():
			if child is SpeechBubble:
				bubble_text = (child.get_child(0) as Label).text
		if player.health.current < hp:
			break
	assert_eq(bubble_text, tr("BUBBLE_GOT_A_MINUTE"), "says his line before grabbing")
	assert_eq(player.health.current, hp - 1, "grab hurts")
	assert_true(player.is_slowed(), "and slows the client")


func test_defeat_gives_score_and_drops() -> void:
	player.global_position = Vector2(-500, -1)
	var enemy: Enemy = _spawn(MICRO, Vector2(60, -1))
	await wait_physics_frames(2)
	var hit := Hitbox.new()
	hit.damage = 99
	world.add_child(hit)
	enemy.hurtbox.receive(hit)
	assert_eq(_state(enemy), &"Out")
	await wait_physics_frames(30)
	assert_false(is_instance_valid(enemy), "vanished")
	assert_eq(GameManager.score, enemy_score(), "score awarded")
	var budgets := get_tree().get_nodes_in_group(&"pickups").filter(
		func(p: Node) -> bool: return (p as Pickup).kind == &"budget")
	assert_gte(budgets.size(), 2, "guaranteed budget drops")


func enemy_score() -> int:
	return (load("res://src/data/enemies/micromanager.tres") as EnemyData).score


func test_manager_in_call_swoops_at_the_client() -> void:
	var enemy: Enemy = _spawn(CALL, Vector2(110, -70))
	var closest := INF
	for i in 150:
		await wait_physics_frames(1)
		closest = minf(closest, enemy.global_position.distance_to(player.global_position + Vector2(0, -22)))
	assert_lt(closest, 20.0, "passes close to the client's chest")
	for i in 300:
		if _state(enemy) == &"Hover":
			break
		await wait_physics_frames(1)
	assert_eq(_state(enemy), &"Hover", "back to hovering")
	assert_almost_eq(enemy.global_position.x, 110.0, 1.0, "at its anchor")


func test_excel_keeper_throws_a_fan_of_three_sheets() -> void:
	var enemy: Enemy = _spawn(EXCEL, Vector2(140, -1))
	await wait_physics_frames(40)
	var sheets := world.get_children().filter(func(n: Node) -> bool: return n is ExcelSheet)
	assert_eq(sheets.size(), 3)
	for sheet: ExcelSheet in sheets:
		assert_lt(sheet.velocity.x, 0.0, "thrown toward the client")
	assert_eq(enemy.facing, -1)


func test_excel_keeper_backs_off_when_close() -> void:
	var enemy: Enemy = _spawn(EXCEL, Vector2(30, -1))
	await wait_physics_frames(5)
	assert_eq(_state(enemy), &"Retreat")
	await wait_physics_frames(20)
	assert_gt(enemy.global_position.x, 30.0, "moved away")


func test_budget_pickup_is_collected() -> void:
	var pickup: Pickup = _spawn(BUDGET, player.global_position + Vector2(0, -2))
	await wait_physics_frames(5)
	assert_false(is_instance_valid(pickup))
	assert_eq(GameManager.budget, 10)
	assert_eq(GameManager.score, 10)


func test_patch_heals_the_client() -> void:
	player.health.damage(2)
	_spawn(PATCH, player.global_position + Vector2(0, -2))
	await wait_physics_frames(5)
	assert_eq(player.health.current, player.stats.max_health - 1)


func test_each_line_once_and_one_bubble_at_a_time() -> void:
	Enemy.said_lines.clear()
	var a: Enemy = add_child_autofree(load("res://src/actors/enemies/micromanager/micromanager.tscn").instantiate())
	var b: Enemy = add_child_autofree(load("res://src/actors/enemies/micromanager/micromanager.tscn").instantiate())
	await wait_physics_frames(1)
	a.say("BUBBLE_GOT_A_MINUTE")
	b.say("BUBBLE_WHO_EDITED")
	assert_eq(get_tree().get_nodes_in_group(&"speech_bubbles").size(), 1, "never two bubbles at once")
	for node in get_tree().get_nodes_in_group(&"speech_bubbles"):
		node.free()
	a.say("BUBBLE_GOT_A_MINUTE")
	assert_eq(get_tree().get_nodes_in_group(&"speech_bubbles").size(), 0, "a joke is told once")
