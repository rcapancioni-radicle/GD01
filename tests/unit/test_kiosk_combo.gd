extends GutTest
## Combo multiplier and the kiosk idle watchdog.

var gm: Node


func before_each() -> void:
	gm = load("res://src/autoload/game_manager.gd").new()
	gm.config = GameConfig.new()
	add_child_autofree(gm)


func test_combo_raises_the_multiplier_every_step_hits() -> void:
	assert_eq(gm.combo_multiplier(), 1)
	for i in gm.config.combo_step:
		gm.register_hit()
	assert_eq(gm.combo_multiplier(), 2)
	assert_eq(gm.add_combo_score(100), 200)
	for i in gm.config.combo_step * 10:
		gm.register_hit()
	assert_eq(gm.combo_multiplier(), gm.config.combo_max_multiplier, "capped")


func test_combo_breaks_when_hit_or_after_the_window() -> void:
	for i in 7:
		gm.register_hit()
	gm.break_combo()
	assert_eq(gm.combo_multiplier(), 1)
	gm.register_hit()
	gm._process(gm.config.combo_window + 0.1)
	assert_eq(gm.combo_hits, 0, "window expired")


func test_watchdog_warns_then_gives_up() -> void:
	var dog := IdleWatchdog.new()
	dog.limit = 20.0
	add_child_autofree(dog)
	dog.set_process(false)
	watch_signals(EventBus)
	assert_false(dog.step(9.0))
	assert_signal_not_emitted(EventBus, "banner_requested")
	assert_false(dog.step(2.0))
	assert_signal_emitted(EventBus, "banner_requested", "warns 10 s before")
	var event := InputEventKey.new()
	event.pressed = true
	dog._input(event)
	assert_eq(dog.idle, 0.0, "any button resets it")


func test_watchdog_disabled_with_zero_limit() -> void:
	var dog := IdleWatchdog.new()
	dog.limit = 0.0
	add_child_autofree(dog)
	dog.set_process(false)
	assert_false(dog.step(1000.0))
