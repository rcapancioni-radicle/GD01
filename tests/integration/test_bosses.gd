extends GutTest
## The two partners as peer bosses: arena, phases, defeat, rewards, resets.

const DATACENTER := preload("res://src/level/datacenter/datacenter.tscn")
const SALES := preload("res://src/level/sales/sales.tscn")

var level: Level


func before_each() -> void:
	Juice.enabled = false
	GameManager.reset_run()


func after_each() -> void:
	Juice.enabled = true
	get_tree().paused = false
	GameManager.reset_run()


func _load(scene: PackedScene) -> Level:
	level = scene.instantiate()
	level.end_of_level_side_effects = false
	add_child_autofree(level)
	await wait_physics_frames(2)
	return level


func _enter_arena() -> void:
	level.player.global_position = Vector2(level.arena_rect.position.x + 64.0, level.arena_rect.end.y - 1.0)
	await wait_physics_frames(3)


func _state() -> StringName:
	return level.boss.state_machine.current_state_name()


func test_bosses_are_peers() -> void:
	var angelo := load("res://src/data/enemies/angelo.tres") as EnemyData
	var roberto := load("res://src/data/enemies/roberto.tres") as EnemyData
	assert_eq(angelo.max_health, roberto.max_health)
	assert_eq(angelo.score, roberto.score)
	var a: Boss = autofree(load("res://src/actors/bosses/angelo/angelo.tscn").instantiate())
	var r: Boss = autofree(load("res://src/actors/bosses/roberto/roberto.tscn").instantiate())
	assert_eq(a.phase2_threshold, r.phase2_threshold)
	assert_eq(a.phase1_attacks.size() + a.phase2_attacks.size() > 0, true)
	for boss: Boss in [a, r]:
		for attack in boss.phase1_attacks + boss.phase2_attacks:
			assert_true(boss.get_node("StateMachine").has_node(NodePath(attack)), "%s has state %s" % [boss.boss_id, attack])


func test_entering_the_arena_starts_the_fight() -> void:
	await _load(DATACENTER)
	assert_eq(_state(), &"Wait")
	await _enter_arena()
	assert_true(level.arena_started)
	assert_eq(_state(), &"Intro")
	var gate := level.tiles.get_cell_source_id(Vector2i(int(level.arena_rect.position.x / 16), 6))
	assert_ne(gate, -1, "the gate closed behind the client")
	assert_eq(level.hud.boss_bar_ratio(), 1.0)


func test_phase_two_below_half_health() -> void:
	await _load(SALES)
	await _enter_arena()
	var hit := Hitbox.new()
	hit.damage = level.boss.health.max_health / 2
	level.add_child(hit)
	level.boss.hurtbox.receive(hit)
	assert_eq(level.boss.phase, 2)


func test_defeating_angelo_releases_the_software_and_grants_select() -> void:
	await _load(DATACENTER)
	await _enter_arena()
	watch_signals(EventBus)
	level.boss.health.kill()
	assert_eq(_state(), &"Defeated")
	await wait_physics_frames(200)
	assert_true(GameManager.is_boss_defeated(&"angelo"))
	assert_true(GameManager.has_upgrade(&"db"), "cross reward: Radicle DB (SELECT)")
	var banners: Array = []
	for i in get_signal_emit_count(EventBus, "banner_requested"):
		banners.append(get_signal_parameters(EventBus, "banner_requested", i)[0])
	assert_has(banners, tr("BOSS_ANGELO_STAMP"))
	assert_has(banners, tr("BANNER_EXIT_OPEN"), "then the way out is announced")
	var exit: LevelExit = level.entities.get_children().filter(func(n: Node) -> bool: return n is LevelExit)[0]
	assert_true(exit.visible, "the elevator appears")
	assert_eq(exit.get_children().filter(func(n: Node) -> bool: return n is ExitPointer).size(), 1, "an arrow on it")
	await wait_seconds(Level.VICTORY_STING + 0.2)
	assert_ne(AudioManager.current_music, &"", "the floor's music comes back")
	assert_eq(GameManager.boss_speed_multiplier(&"roberto"), 1.0 + GameManager.config.second_boss_speed_bonus)


func test_defeating_roberto_signs_the_contract_and_grants_the_shield() -> void:
	await _load(SALES)
	await _enter_arena()
	level.boss.health.kill()
	await wait_physics_frames(200)
	assert_true(GameManager.is_boss_defeated(&"roberto"))
	assert_true(GameManager.has_upgrade(&"contract"))
	# The shield stops one hit.
	var hit := Hitbox.new()
	hit.damage = 1
	level.add_child(hit)
	var hp := level.player.health.current
	level.player.hurtbox.receive(hit)
	assert_eq(level.player.health.current, hp, "blocked by the signed contract")
	assert_false(level.player.contract_ready(), "recharging")


func test_losing_a_life_in_the_arena_resets_the_fight() -> void:
	await _load(DATACENTER)
	await _enter_arena()
	var hit := Hitbox.new()
	hit.damage = 6
	level.add_child(hit)
	level.boss.hurtbox.receive(hit)
	level.player.kill()
	await wait_physics_frames(int(level.player.stats.death_delay * 60) + 5)
	assert_false(level.arena_started)
	assert_eq(_state(), &"Wait")
	assert_eq(level.boss.health.current, level.boss.health.max_health)
	var gate := level.tiles.get_cell_source_id(Vector2i(int(level.arena_rect.position.x / 16), 6))
	assert_eq(gate, -1, "gate open again")


func test_mercy_after_two_deaths_weakens_the_partner() -> void:
	await _load(DATACENTER)
	var full := level.boss.health.max_health
	for death in 2:
		await _enter_arena()
		level.player.kill()
		await wait_physics_frames(int(level.player.stats.death_delay * 60) + 5)
		if death == 0:
			assert_eq(level.boss.health.current, full, "one death: the fight restarts as it was")
	var expected := ceili(full * (1.0 - GameManager.config.mercy_boss_damage))
	assert_eq(level.boss.health.current, expected, "two deaths: the partner restarts weakened")
	await _enter_arena()
	assert_almost_eq(level.hud.boss_bar_ratio(), float(expected) / full, 0.02, "the bar shows it")


func test_roberto_is_untouchable_behind_his_clauses() -> void:
	await _load(SALES)
	await _enter_arena()
	var clause := ClauseBarrier.new()
	level.boss.spawn(clause, level.boss.global_position + Vector2(-40, 0))
	await wait_physics_frames(2)
	assert_true(level.boss.health.invulnerable)
	clause.tear()
	await wait_physics_frames(2)
	assert_false(level.boss.health.invulnerable)


func test_handshake_takes_budget() -> void:
	await _load(SALES)
	GameManager.add_budget(100)
	var grab: Hitbox = level.boss.get_node("%GrabHitbox")
	level.player.hurtbox.receive(grab)
	assert_eq(GameManager.budget, 100 - grab.steal_budget)


func test_drop_table_opens_and_restores_the_floor() -> void:
	await _load(DATACENTER)
	var cell := Vector2i(60, 13)
	var crater := Crater.new()
	crater.tiles = level.tiles
	crater.cells = [cell] as Array[Vector2i]
	level.entities.add_child(crater)
	await wait_seconds(Crater.WARNING + 0.2)
	assert_eq(level.tiles.get_cell_source_id(cell), -1, "dropped")
	await wait_seconds(Crater.OPEN + 0.2)
	assert_ne(level.tiles.get_cell_source_id(cell), -1, "restored")


func test_boss_select_blocks_a_beaten_partner() -> void:
	GameManager.defeat_boss(&"angelo")
	var select := BossSelect.new()
	add_child_autofree(select)
	watch_signals(select)
	assert_eq(select.index, 1, "starts on the partner still to face")
	select.select(0)
	assert_false(select.choose(), "Angelo is already beaten")
	select.select(1)
	assert_true(select.choose())
	assert_signal_emitted_with_parameters(select, "chosen", [&"roberto"])
	assert_false(get_tree().paused)


func test_records_are_banked_across_levels() -> void:
	GameManager.set_records_total(4)
	GameManager.collect_record()
	GameManager.collect_record()
	GameManager.bank_records()
	GameManager.set_records_total(6)
	GameManager.collect_record()
	assert_eq(GameManager.records_percent(), 30, "3 of 10 over the whole run")


func test_finale_adds_the_final_bonus() -> void:
	GameManager.icons_freed = 2
	var finale: Control = load("res://src/ui/finale/finale.tscn").instantiate()
	finale.change_scene_when_done = false
	add_child_autofree(finale)
	assert_eq(finale.compute_bonus(), GameManager.records_percent() * 100 + 2000)


func test_delete_removes_the_nearest_platform() -> void:
	await _load(DATACENTER)
	await _enter_arena()
	level.boss.state_machine.transition_to(&"Delete")
	var cell := Vector2i(58, 10)  # rack platform near the arena entrance
	assert_ne(level.tiles.get_cell_source_id(cell), -1)
	await wait_seconds(Crater.WARNING + 0.2)
	assert_eq(level.tiles.get_cell_source_id(cell), -1, "platform deleted")
	await wait_seconds(Crater.OPEN + 0.2)
	assert_ne(level.tiles.get_cell_source_id(cell), -1, "and restored")


func test_upselling_modules_home_in_on_the_client() -> void:
	await _load(SALES)
	await _enter_arena()
	level.boss.state_machine.transition_to(&"Upselling")
	await wait_physics_frames(2)
	var modules := get_tree().get_nodes_in_group(&"boss_fx").filter(func(n: Node) -> bool: return n is BossProjectile)
	assert_eq(modules.size(), 2)
	for m: BossProjectile in modules:
		assert_gt(m.homing_turn, 0.0)


func _projectiles() -> Array:
	return get_tree().get_nodes_in_group(&"boss_fx").filter(func(n: Node) -> bool: return n is BossProjectile)


func test_data_driven_volleys_and_rains_fire() -> void:
	await _load(DATACENTER)
	await _enter_arena()
	level.boss.state_machine.transition_to(&"ApiVolley")
	await wait_seconds(1.0)
	assert_gte(_projectiles().size(), 2, "GET and POST")
	level.boss.state_machine.transition_to(&"NodeModules")
	await wait_seconds(2.4)
	var packages := _projectiles().filter(func(p: BossProjectile) -> bool: return p.fall_gravity > 0.0)
	assert_gt(packages.size(), 0, "packages falling")


func test_roberto_quotes_and_invoices_fire() -> void:
	await _load(SALES)
	await _enter_arena()
	level.boss.state_machine.transition_to(&"Quotes")
	await wait_seconds(1.1)
	assert_gte(_projectiles().size(), 2, "a burst of quotes")
	for p in _projectiles():
		p.queue_free()
	level.boss.state_machine.transition_to(&"Invoices")
	await wait_seconds(1.5)
	assert_gt(_projectiles().size(), 2, "invoices raining")
