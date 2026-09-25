extends GutTest
## Upgrades on the client: ERP, Firewall, Patch, CRM homing cards, SELECT beam.

const PLAYER_SCENE := preload("res://src/actors/player/player.tscn")
const MICRO := preload("res://src/actors/enemies/micromanager/micromanager.tscn")

var world: Node2D
var player: Player


func _item(id: StringName) -> StoreItem:
	return load("res://src/data/store/%s.tres" % id) as StoreItem


func before_each() -> void:
	Juice.enabled = false
	GameManager.reset_run()
	GameManager.add_budget(5000)
	world = Node2D.new()
	add_child_autofree(world)
	var floor := StaticBody2D.new()
	var shape := CollisionShape2D.new()
	shape.shape = WorldBoundaryShape2D.new()
	floor.add_child(shape)
	world.add_child(floor)
	player = PLAYER_SCENE.instantiate()
	player.use_device_input = false
	player.projectile_parent = world
	world.add_child(player)
	player.global_position = Vector2(0, -1)
	await wait_physics_frames(3)


func after_each() -> void:
	Juice.enabled = true
	GameManager.reset_run()


func _enemy_at(x: float) -> Enemy:
	var enemy: Enemy = MICRO.instantiate()
	enemy.position = Vector2(x, -1)
	world.add_child(enemy)
	enemy.state_machine.set_physics_process(false)
	return enemy


func test_erp_adds_melee_damage() -> void:
	var base := player.melee_hitbox.damage
	GameManager.buy(_item(&"erp"))
	assert_eq(player.melee_hitbox.damage, base + 1)


func test_firewall_adds_max_energy() -> void:
	GameManager.buy(_item(&"firewall"))
	assert_eq(player.health.max_health, player.stats.max_health + 1)
	assert_eq(player.health.current, player.health.max_health)


func test_patch_restores_all_energy() -> void:
	player.health.invulnerability_time = 0.0
	player.health.damage(3)
	GameManager.buy(_item(&"patch"))
	assert_eq(player.health.current, player.health.max_health)


func test_select_needs_radicle_db() -> void:
	assert_false(player.can_select())
	player.input.special_pressed = true
	await wait_physics_frames(2)
	assert_ne(player.state_machine.current_state_name(), &"Select")
	GameManager.buy(_item(&"db"))
	assert_true(player.can_select())


func test_select_beam_hits_the_whole_row() -> void:
	GameManager.buy(_item(&"db"))
	var near := _enemy_at(60)
	var far := _enemy_at(200)
	await wait_physics_frames(2)
	player.input.special_pressed = true
	await wait_physics_frames(6)
	assert_eq(near.health.current, near.data.max_health - player.stats.select_damage)
	assert_eq(far.health.current, far.data.max_health - player.stats.select_damage)
	assert_false(player.can_select(), "cooling down")


func test_crm_cards_home_in_on_managers() -> void:
	GameManager.buy(_item(&"crm"))
	var enemy := _enemy_at(110)
	enemy.global_position = Vector2(110, -60)  # above the card's straight path
	await wait_physics_frames(2)
	player.input.attack_pressed = true
	await wait_physics_frames(5)
	var card := world.get_children().filter(func(n: Node) -> bool: return n is BusinessCard)[0] as BusinessCard
	assert_true(card.homing)
	await wait_physics_frames(4)
	assert_lt(card.velocity.y, 0.0, "turns up toward the manager")
