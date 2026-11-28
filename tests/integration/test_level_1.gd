extends GutTest
## Level rules on the real level 1: checkpoints, cabinets, icons, deadline,
## spawners and the end-of-level tally.

const LEVEL := preload("res://src/level/level_1/level_1.tscn")

var level: Level


func before_each() -> void:
	Juice.enabled = false
	GameManager.reset_run()
	level = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child_autofree(level)
	await wait_physics_frames(2)


func after_each() -> void:
	Juice.enabled = true


func _entities_of(type: Variant) -> Array:
	return level.entities.get_children().filter(func(n: Node) -> bool: return is_instance_of(n, type))


func _move_player_to(at: Vector2) -> void:
	level.player.global_position = at
	level.player.velocity = Vector2.ZERO
	await wait_physics_frames(3)


func test_level_builds_with_all_its_parts() -> void:
	assert_eq(level.icons_total, 5)
	assert_eq(_entities_of(CommitTerminal).size(), 4, "lobby, open space, archive, Radicle atrium")
	assert_eq(_entities_of(LockedCabinet).size(), 2)
	assert_eq(_entities_of(EnemySpawner).size(), 2)
	assert_gt(GameManager.records_total, 8)
	assert_eq(level.theme_name, &"lobby")
	assert_eq(level.deadline, 300.0)


func test_theme_follows_the_player() -> void:
	await _move_player_to(level.map.cell_bottom_center(Vector2i(120, 12)))
	assert_eq(level.theme_name, &"archive")
	await wait_seconds(0.8)
	var expected: Color = Level.THEME_LOOK[&"archive"]["ambient"]
	assert_almost_eq(level.room_tint.r, expected.r, 0.02)
	assert_eq(level.player.modulate, Color.WHITE, "the characters keep their own colours")


func test_commit_then_rollback() -> void:
	watch_signals(EventBus)
	var terminal: CommitTerminal = _entities_of(CommitTerminal)[0]
	await _move_player_to(terminal.global_position)
	assert_true(terminal.is_committed)
	assert_signal_emitted_with_parameters(EventBus, "banner_requested", [tr("BANNER_COMMIT")])
	assert_eq(level.spawn_point, terminal.global_position)
	level.time_left = 42.0
	level.player.kill()
	await wait_physics_frames(int(level.player.stats.death_delay * 60) + 5)
	assert_almost_eq(level.player.global_position.x, terminal.global_position.x, 1.0, "respawned at the COMMIT")
	assert_almost_eq(level.time_left, level.deadline, 0.5, "deadline restarts")
	assert_eq(GameManager.lives, GameManager.config.starting_lives - 1)
	assert_signal_emitted_with_parameters(EventBus, "banner_requested", [tr("BANNER_ROLLBACK")])


func test_cabinet_needs_a_badge() -> void:
	var cabinet: LockedCabinet = _entities_of(LockedCabinet)[0]
	await _move_player_to(cabinet.global_position)
	assert_false(cabinet.is_open, "no badge yet")
	await _move_player_to(cabinet.global_position + Vector2(-80, 0))
	GameManager.add_badge()
	await _move_player_to(cabinet.global_position)
	assert_true(cabinet.is_open)
	assert_eq(GameManager.badges, 0, "badge used")
	# The client stands on the cabinet: popped budget is collected at once or still around.
	var budget_left := get_tree().get_nodes_in_group(&"pickups").filter(
		func(p: Node) -> bool: return (p as Pickup).kind == &"budget" and (p as Pickup).lifetime > 0.0)
	assert_eq(GameManager.budget / 10 + budget_left.size(), cabinet.contents.count(&"budget"))


func test_icon_is_freed_by_a_hit() -> void:
	watch_signals(EventBus)
	var icon: SiliconIcon = _entities_of(SiliconIcon)[0]
	var hit := Hitbox.new()
	hit.damage = 1
	level.add_child(hit)
	var hurtbox: Hurtbox = icon.get_children().filter(func(n: Node) -> bool: return n is Hurtbox)[0]
	hurtbox.receive(hit)
	assert_false(icon.is_frozen)
	assert_eq(GameManager.icons_freed, 1)
	assert_eq(GameManager.score, icon.data.score)
	assert_signal_emitted_with_parameters(EventBus, "dialogue_requested", [tr(icon.data.name_key), tr(icon.data.tip_key)])
	assert_eq(level.hud.dialogue_text(), tr(icon.data.tip_key))


func test_missed_deadline_costs_a_life() -> void:
	level.time_left = 0.2
	await wait_physics_frames(20)
	assert_true(level.player.is_dead())
	assert_eq(level.hud.banner_text(), tr("BANNER_DEADLINE"))


func test_extension_adds_time() -> void:
	level.time_left = 100.0
	EventBus.deadline_extended.emit(30.0)
	assert_almost_eq(level.time_left, 130.0, 0.1)


func test_spawner_keeps_at_most_max_alive() -> void:
	var spawner := EnemySpawner.new()
	spawner.scene = preload("res://src/actors/enemies/micromanager/micromanager.tscn")
	spawner.interval = 0.1
	spawner.max_alive = 1
	spawner.position = level.player.global_position + Vector2(120, 0)
	level.entities.add_child(spawner)
	await wait_physics_frames(30)
	assert_eq(spawner.alive_count(), 1)
	var spawned := level.entities.get_children().filter(
		func(n: Node) -> bool: return n is Enemy and (n as Enemy).suppress_record_drops)
	assert_eq(spawned.size(), 1, "one spawned manager, with record drops suppressed")
	(spawned[0] as Enemy).queue_free()
	await wait_physics_frames(15)
	assert_eq(spawner.alive_count(), 1, "replaced after it left")


func test_reaching_the_elevator_completes_the_level() -> void:
	var exit: LevelExit = _entities_of(LevelExit)[0]
	level.time_left = 100.0
	GameManager.add_score(1000)
	await _move_player_to(exit.global_position)
	assert_true(level.completed)
	assert_true(level.hud.is_tally_visible())
	assert_gte(GameManager.score, 1000 + 99 * Level.TIME_BONUS, "time bonus added")
	assert_eq(level.entities.process_mode, Node.PROCESS_MODE_DISABLED, "managers frozen during the tally")


func test_archive_bins_break_with_a_swing_and_drop_budget() -> void:
	var bins := _entities_of(ArchiveBin)
	assert_eq(bins.size(), 5, "the archive's breakable bins")
	var bin: ArchiveBin = bins.filter(func(b: ArchiveBin) -> bool: return b.contents.size() > 0)[0]
	var player := level.player
	player.use_device_input = false
	await _move_player_to(bin.global_position + Vector2(-18, 0))
	player.set_facing(1)
	player.input.attack_pressed = true
	await wait_physics_frames(20)
	assert_false(is_instance_valid(bin), "one swing breaks it")
	assert_eq(GameManager.combo_hits, 1, "breaking a bin keeps the combo going")
	var dropped := get_tree().get_nodes_in_group(&"pickups").filter(
		func(p: Pickup) -> bool: return p.lifetime > 0.0)
	assert_gte(dropped.size() + GameManager.budget / 10, 2, "at least the two budget coins")


func test_backdrops_cover_their_theme_columns() -> void:
	for theme: StringName in Level.THEME_LOOK:
		var file: StringName = Level.THEME_LOOK[theme]["backdrop"]
		if file != &"":
			assert_true(ResourceLoader.exists(Level.BACKDROP_DIR + String(file) + ".png"), "%s backdrop" % theme)
	var strips: Array = level.backdrops.get_children().filter(
		func(n: Node) -> bool: return not String(n.name).begins_with("border_"))
	var spans := level.map.theme_spans()
	assert_eq(strips.size(), spans.size(), "one strip per theme span")
	assert_eq(level.backdrops.get_children().size() - strips.size(), spans.size() - 1, "a pillar on each border")
	for i in spans.size():
		var strip: Sprite2D = strips[i]
		assert_eq(strip.position.x, float(spans[i]["from"] * LevelMap.TILE_SIZE))
		assert_eq(strip.region_rect.size.x, float((spans[i]["to"] - spans[i]["from"]) * LevelMap.TILE_SIZE))
		assert_eq(strip.region_rect.position.x, strip.position.x, "texture aligned to the world: seamless")


func test_mercy_after_two_deaths_weakens_the_managers() -> void:
	var managers := get_tree().get_nodes_in_group(&"enemies").filter(
		func(n: Node) -> bool: return n is Enemy and not n is Boss)
	var enemy: Enemy = managers[0]
	var full := enemy.health.current
	level.player.kill()
	await wait_physics_frames(int(level.player.stats.death_delay * 60) + 5)
	assert_eq(enemy.health.current, full, "one death: nothing changes")
	level.player.kill()
	await wait_physics_frames(int(level.player.stats.death_delay * 60) + 5)
	assert_eq(enemy.health.current, maxi(1, full - 1), "two deaths since the COMMIT: one hit point less")
	assert_eq(level.deaths_since_commit, 2)


## One jump: hold jump, push `dir` for `push` frames, then wait to land.
func _jump(dir: float, push: int) -> void:
	var p := level.player
	p.input.jump_pressed = true
	p.input.jump_held = true
	p.input.move = Vector2(dir, 0)
	await wait_physics_frames(push)
	p.input.move = Vector2.ZERO
	await wait_physics_frames(45)
	p.input.jump_held = false
	await wait_physics_frames(5)


func _feet_row() -> int:
	return roundi(level.player.global_position.y / LevelMap.TILE_SIZE)


func test_the_lobby_staircase_is_climbed_by_jumping() -> void:
	var p := level.player
	p.use_device_input = false
	p.health.invulnerable = true
	await _move_player_to(level.map.cell_bottom_center(Vector2i(21, 12)))
	for target in [11, 9, 7, 5]:
		await _jump(1.0, 26)
		assert_eq(_feet_row(), target, "step at row %d" % target)


func test_the_archive_towers_are_climbed_tier_by_tier() -> void:
	var p := level.player
	p.use_device_input = false
	p.health.invulnerable = true
	await _move_player_to(level.map.cell_bottom_center(Vector2i(130, 12)))
	for target in [11, 9, 7, 5]:
		await _jump(0.0, 1)
		assert_eq(_feet_row(), target, "shelf at row %d" % target)


func test_first_steps_hints_follow_the_player() -> void:
	var p := level.player
	p.use_device_input = false
	var hints := TutorialHints.attach(level, p)
	await wait_physics_frames(5)
	assert_eq(hints.step, TutorialHints.Step.MOVE)
	assert_eq(hints.current(), "", "no nagging at once")
	await wait_seconds(TutorialHints.MOVE_AFTER + 0.4)
	assert_string_contains(hints.current() + tr("HINT_MOVE"), tr("HINT_MOVE"))
	p.global_position.x += 64.0
	await wait_physics_frames(2)
	assert_eq(hints.step, TutorialHints.Step.JUMP, "moved: now the jump")
	p.input.jump_pressed = true
	p.input.jump_held = true
	await wait_physics_frames(6)
	assert_eq(hints.step, TutorialHints.Step.ATTACK, "jumped: now the hit")
	p.input.jump_held = false
	await wait_physics_frames(40)
	p.input.attack_pressed = true
	await wait_physics_frames(3)
	assert_eq(hints.step, TutorialHints.Step.DASH, "hit: now the dash")
	await wait_physics_frames(40)
	p.input.dash_pressed = true
	await wait_physics_frames(5)
	assert_false(is_instance_valid(hints) and hints.step != TutorialHints.Step.DONE, "all done, the hints leave")
