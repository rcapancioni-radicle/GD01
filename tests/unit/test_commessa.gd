extends GutTest
## COMMESSA mode logic: seeded chunk maps, module offers, triangle, daily seed, bests.

const CONFIG := preload("res://src/data/commessa/commessa_config.tres")
const TEST_SAVE := "user://test_commessa_save.json"


func before_each() -> void:
	GameManager.reset_run()


func after_all() -> void:
	GameManager.reset_run()
	SaveManager.save_path = "user://save.json"
	SaveManager.load_game()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))


func _run(seed_value: int, phase: int = 0) -> CommessaRun:
	var run := CommessaRun.create(CONFIG, seed_value, false)
	run.triangle = CONFIG.triangles[0]
	run.phase = phase
	return run


func test_every_chunk_has_the_same_height_and_a_floor() -> void:
	var ids: Array[String] = []
	ids.append_array(CONFIG.start_chunks)
	ids.append_array(CONFIG.middle_chunks)
	ids.append_array(CONFIG.end_chunks)
	ids.append_array(CONFIG.arena_chunks.values())
	for id in ids:
		var chunk := LevelMap.load_file(CONFIG.chunk_path(id))
		assert_eq(chunk.height, CommessaBuilder.HEIGHT, "%s height" % id)
		assert_true(chunk.rows[0].replace("#", "") == "", "%s has a ceiling" % id)


func test_same_seed_same_map() -> void:
	assert_eq(CommessaBuilder.build(_run(42), CONFIG), CommessaBuilder.build(_run(42), CONFIG))
	assert_ne(CommessaBuilder.chunk_ids(_run(42), CONFIG), CommessaBuilder.chunk_ids(_run(7), CONFIG),
			"another seed, another route (for these seeds)")


func test_phase_map_is_walled_with_spawn_and_exit() -> void:
	for phase in 2:
		var map := LevelMap.parse(CommessaBuilder.build(_run(3, phase), CONFIG))
		assert_eq(map.height, CommessaBuilder.HEIGHT)
		assert_ne(map.spawn, Vector2i(-1, -1), "spawn")
		assert_eq(map.char_at(Vector2i(0, 5)), "#", "left wall")
		assert_eq(map.char_at(Vector2i(map.width - 1, 5)), "#", "right wall")
		var chars := map.entities.map(func(e: Dictionary) -> String: return e["char"])
		assert_has(chars, "E", "elevator")
		assert_has(chars, "S", "Store before the next phase")
		var middles := CommessaBuilder.chunk_ids(_run(3, phase), CONFIG).size() - 2
		assert_eq(middles, CONFIG.middle_per_phase[phase])


func test_last_phase_ends_in_the_partners_arena() -> void:
	var run := _run(11, 2)
	var map := LevelMap.parse(CommessaBuilder.build(run, CONFIG))
	var arena := map.directives_named("arena")
	assert_eq(arena.size(), 1)
	assert_eq(int(arena[0][2]), map.width - 1, "the arena closes on the right wall")
	var boss_char := "A" if run.boss_id == &"angelo" else "R"
	var chars := map.entities.map(func(e: Dictionary) -> String: return e["char"])
	assert_has(chars, boss_char)


func test_deadline_follows_the_triangle_and_cloud() -> void:
	var run := _run(5)
	var chunks := CommessaBuilder.chunk_ids(run, CONFIG).size()
	var base := CommessaBuilder.deadline(run, CONFIG, chunks)
	assert_eq(base, int(chunks * CONFIG.seconds_per_chunk))
	run.triangle = CONFIG.triangle(&"cheap_good")
	assert_eq(CommessaBuilder.deadline(run, CONFIG, chunks), int(chunks * CONFIG.seconds_per_chunk * 0.7))
	run.modules.append(&"cloud")
	assert_eq(CommessaBuilder.deadline(run, CONFIG, chunks), int(chunks * CONFIG.seconds_per_chunk * 0.7 + CONFIG.cloud_seconds))


func test_module_offers_are_distinct_seeded_and_skip_exhausted() -> void:
	var run := _run(9)
	var offers := run.module_offers(CONFIG)
	assert_eq(offers.size(), CONFIG.offers)
	var ids := offers.map(func(m: CommessaModule) -> StringName: return m.id)
	for id in ids:
		assert_eq(ids.count(id), 1, "no duplicates")
	assert_eq(ids, _run(9).module_offers(CONFIG).map(func(m: CommessaModule) -> StringName: return m.id))
	run.modules = [&"erp", &"crm", &"db", &"workflow", &"api", &"firewall", &"firewall"]
	for phase in 3:
		run.phase = phase
		for m in run.module_offers(CONFIG):
			assert_has([&"backup", &"cloud"], m.id, "only stackable modules are left")


func test_picking_a_module_grants_the_upgrade() -> void:
	var run := _run(1)
	GameManager.commessa = run
	var lives := GameManager.lives
	run.pick_module(CONFIG.module(&"backup"))
	run.pick_module(CONFIG.module(&"api"))
	assert_true(GameManager.has_upgrade(&"api"))
	assert_eq(GameManager.lives, lives + 1, "backup: one more life")
	assert_eq(run.modules, [&"backup", &"api"] as Array[StringName])


func test_triangle_effects() -> void:
	var run := _run(1)
	GameManager.commessa = run
	run.triangle = CONFIG.triangle(&"fast_cheap")
	assert_eq(GameManager.enemy_health_bonus(), 1, "quality sacrificed: tougher managers")
	run.triangle = CONFIG.triangle(&"fast_good")
	GameManager.add_budget(10)
	assert_eq(GameManager.budget, GameManager.config.starting_budget + 5, "budget sacrificed: half")
	GameManager.commessa = null
	assert_eq(GameManager.enemy_health_bonus(), 0, "arcade story unaffected")


func test_daily_seed_is_the_date() -> void:
	assert_eq(CommessaRun.daily_seed({"year": 2026, "month": 9, "day": 26}), 20260926)
	var a := CommessaRun.create(CONFIG, 20260926, true)
	var b := CommessaRun.create(CONFIG, 20260926, true)
	assert_eq(a.sector, b.sector)
	assert_eq(a.boss_id, b.boss_id)


func test_bests_are_saved_and_the_daily_resets_the_next_day() -> void:
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset()
	var first := SaveManager.record_commessa(1000, 20260926)
	assert_true(first["new_best"])
	assert_true(first["new_daily"])
	var lower := SaveManager.record_commessa(500, 20260926)
	assert_false(lower["new_daily"])
	assert_eq(lower["daily_best"], 1000)
	var next_day := SaveManager.record_commessa(300, 20260927)
	assert_true(next_day["new_daily"], "a new day, a new challenge")
	assert_eq(next_day["best"], 1000)
	assert_eq(SaveManager.daily_best(20260926), 0, "yesterday's best is gone")
	assert_eq(SaveManager.daily_best(20260927), 300)
