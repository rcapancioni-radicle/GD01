extends GutTest
## COMMESSA mode scenes: briefing, a built phase, the module choice, the results.

const CONFIG := preload("res://src/data/commessa/commessa_config.tres")
const LEVEL := preload("res://src/level/commessa/commessa_level.tscn")
const BRIEFING := preload("res://src/ui/commessa/commessa_briefing.tscn")
const TEST_SAVE := "user://test_commessa_flow.json"


func before_each() -> void:
	Juice.enabled = false
	GameManager.reset_run()
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset()


func after_each() -> void:
	Juice.enabled = true
	get_tree().paused = false


func after_all() -> void:
	GameManager.reset_run()
	SaveManager.save_path = "user://save.json"
	SaveManager.load_game()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))


func _start(seed_value: int, phase: int = 0) -> CommessaRun:
	var run := CommessaRun.create(CONFIG, seed_value, false)
	run.triangle = CONFIG.triangles[0]
	run.phase = phase
	GameManager.commessa = run
	return run


func _level() -> CommessaLevel:
	var level: CommessaLevel = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child_autofree(level)
	return level


func test_briefing_offers_the_triangle() -> void:
	var run := _start(4)
	var briefing: CommessaBriefing = BRIEFING.instantiate()
	briefing.change_scene_on_choice = false
	add_child_autofree(briefing)
	assert_eq(briefing.choice.cards.size(), CONFIG.triangles.size())
	briefing.choice.index = 2
	briefing.choice.choose()
	assert_eq(run.triangle, CONFIG.triangles[2])


func test_a_phase_is_built_from_its_chunks() -> void:
	_start(8)
	var level := _level()
	await wait_physics_frames(2)
	assert_eq(level.map.width, LevelMap.parse(CommessaBuilder.build(GameManager.commessa, CONFIG)).width)
	assert_gt(level.get_node("%Entities").get_child_count(), 5)
	assert_gt(level.deadline, 0.0)
	assert_true(level.player.is_on_floor(), "the client lands on the start chunk")


func test_after_a_phase_a_module_then_the_next_phase() -> void:
	var run := _start(8)
	var level := _level()
	await wait_physics_frames(2)
	level.complete()
	level._after_tally()
	assert_not_null(level.module_select)
	assert_true(get_tree().paused, "the choice pauses the game")
	var offered := level.module_select.offers[0]
	level.module_select.choose()
	assert_false(get_tree().paused)
	assert_eq(run.phase, 1)
	assert_has(run.modules, offered.id)
	assert_true(GameManager.has_upgrade(offered.id))


func test_go_live_shows_the_results_with_the_triangle_bonus() -> void:
	var run := _start(8, 2)
	run.triangle = CONFIG.triangle(&"fast_cheap")
	var level := _level()
	await wait_physics_frames(2)
	assert_not_null(level.boss, "the partner waits in the arena")
	GameManager.add_score(1000)
	level.complete()
	var before := GameManager.score + run.project_bonus()
	level._after_tally()
	assert_not_null(level.results)
	assert_eq(GameManager.score, before + roundi(before * 0.3), "goal bonus, then the triangle")
	assert_string_contains(level.results.text(), tr("COMMESSA_NEW_RECORD"))
	assert_eq(int(SaveManager.data["commessa"]["best"]), GameManager.score)


func test_tougher_managers_when_quality_is_sacrificed() -> void:
	var run := _start(8)
	run.triangle = CONFIG.triangle(&"fast_cheap")
	var level := _level()
	await wait_physics_frames(2)
	for node in level.get_node("%Entities").get_children():
		if node is Enemy and not node is Boss:
			assert_eq((node as Enemy).health.max_health, (node as Enemy).data.max_health + 1)
			return
	fail_test("no manager in the phase")


func test_a_phase_records_the_projects_goal() -> void:
	var run := _start(8)
	var level := _level()
	await wait_physics_frames(2)
	level.time_left = 42.0
	level.complete()
	assert_eq(run.time_left_total, 42)
	assert_eq(run.clean_phases, 1, "no life lost")


func test_results_against_a_colleagues_challenge() -> void:
	var run := _start(8, 2)
	run.challenge_score = 999999
	var level := _level()
	await wait_physics_frames(2)
	level.complete()
	level._after_tally()
	assert_string_contains(level.results.text(), tr("COMMESSA_CHALLENGE_SHORT") % (999999 - GameManager.score))
	assert_string_contains(level.results.text(), tr(run.project.result_key) % run.project.measure(run))


func test_results_share_menu() -> void:
	var run := _start(8, 2)
	var results := CommessaResults.new()
	results.sharing = true
	results.setup(run, 1000, 300, {})
	add_child_autofree(results)
	assert_eq(results.menu().get_child_count(), 3, "challenge, manager, continue")
	results._process(CommessaResults.MIN_SECONDS)
	assert_true(results.menu().visible)
	watch_signals(results)
	results.menu().sounds = false
	results.menu().tap(CommessaResults.Row.CONTINUE)
	assert_signal_emitted(results, "closed")
