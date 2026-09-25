extends GutTest
## GameManager run state, cabinet credits and boss parity rules.

var gm: Node


func before_each() -> void:
	gm = load("res://src/autoload/game_manager.gd").new()
	gm.config = GameConfig.new()
	add_child_autofree(gm)


func test_reset_uses_config() -> void:
	assert_eq(gm.score, 0)
	assert_eq(gm.lives, gm.config.starting_lives)
	assert_eq(gm.budget, gm.config.starting_budget)


func test_score_ignores_non_positive_and_caps() -> void:
	gm.add_score(-10)
	assert_eq(gm.score, 0)
	gm.add_score(gm.config.max_score + 1)
	assert_eq(gm.score, gm.config.max_score)


func test_spend_budget_fails_without_funds() -> void:
	gm.add_budget(100)
	assert_false(gm.spend_budget(150))
	assert_eq(gm.budget, 100)
	assert_true(gm.spend_budget(60))
	assert_eq(gm.budget, 40)


func test_lose_budget_returns_amount_actually_lost() -> void:
	gm.add_budget(30)
	assert_eq(gm.lose_budget(50), 30)
	assert_eq(gm.budget, 0)


func test_losing_last_life_is_game_over() -> void:
	watch_signals(EventBus)
	gm.lives = 2
	assert_false(gm.lose_life())
	assert_true(gm.lose_life())
	assert_signal_emitted(EventBus, "game_over")


func test_continue_resets_score_but_keeps_budget_and_bosses() -> void:
	gm.add_score(500)
	gm.add_budget(200)
	gm.defeat_boss(&"angelo")
	gm.lives = 0
	gm.continue_game()
	assert_eq(gm.score, 0)
	assert_eq(gm.lives, gm.config.starting_lives)
	assert_eq(gm.budget, 200)
	assert_true(gm.is_boss_defeated(&"angelo"))


func test_records_percent() -> void:
	gm.set_records_total(8)
	for i in 6:
		gm.collect_record()
	assert_eq(gm.records_percent(), 75)
	for i in 5:
		gm.collect_record()
	assert_eq(gm.records_collected, 8, "cannot exceed total")


func test_records_percent_without_records_is_zero() -> void:
	assert_eq(gm.records_percent(), 0)


# --- Credits ---

func test_free_play_starts_without_coins() -> void:
	gm.config.free_play = true
	assert_true(gm.new_game())
	assert_eq(gm.credits, 0)


func test_coin_mode_needs_and_consumes_a_credit() -> void:
	gm.config.free_play = false
	assert_false(gm.new_game())
	gm.insert_coin()
	assert_true(gm.new_game())
	assert_eq(gm.credits, 0)


func test_credits_are_capped() -> void:
	for i in gm.config.max_credits + 3:
		gm.insert_coin()
	assert_eq(gm.credits, gm.config.max_credits)


# --- Bosses are peers ---

func test_unknown_or_repeated_boss_is_ignored() -> void:
	gm.defeat_boss(&"nobody")
	gm.defeat_boss(&"roberto")
	gm.defeat_boss(&"roberto")
	assert_eq(gm.defeated_bosses, [&"roberto"] as Array[StringName])


func test_all_bosses_defeated_in_any_order() -> void:
	watch_signals(EventBus)
	gm.defeat_boss(&"roberto")
	assert_false(gm.are_all_bosses_defeated())
	gm.defeat_boss(&"angelo")
	assert_true(gm.are_all_bosses_defeated())
	assert_signal_emit_count(EventBus, "all_bosses_defeated", 1)


func test_first_boss_has_no_speed_bonus() -> void:
	assert_eq(gm.boss_speed_multiplier(&"angelo"), 1.0)
	assert_eq(gm.boss_speed_multiplier(&"roberto"), 1.0)


func test_second_boss_bonus_is_symmetric() -> void:
	var expected: float = 1.0 + gm.config.second_boss_speed_bonus
	gm.defeat_boss(&"angelo")
	var roberto_second: float = gm.boss_speed_multiplier(&"roberto")
	gm.reset_run()
	gm.defeat_boss(&"roberto")
	var angelo_second: float = gm.boss_speed_multiplier(&"angelo")
	assert_eq(roberto_second, expected)
	assert_eq(angelo_second, expected)


func test_badges_are_consumed() -> void:
	assert_false(gm.use_badge())
	gm.add_badge()
	gm.add_badge()
	assert_true(gm.use_badge())
	assert_eq(gm.badges, 1)
	gm.reset_run()
	assert_eq(gm.badges, 0)
