extends GutTest
## Game flow: menus, options, continue, game over, initials, leaderboard, store.

const TEST_SAVE := "user://test_flow_save.json"
const LEVEL := preload("res://src/level/level_1/level_1.tscn")

var _saved_path: String


func _action(name: StringName) -> InputEventAction:
	var event := InputEventAction.new()
	event.action = name
	event.pressed = true
	return event


func before_each() -> void:
	Juice.enabled = false
	_saved_path = SaveManager.save_path
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset()
	GameManager.reset_run()


func after_each() -> void:
	SaveManager.reset()
	SaveManager.save_path = _saved_path
	SaveManager.load_game()
	SaveManager.apply_settings()
	get_tree().paused = false
	Juice.enabled = true


func test_menu_list_navigation() -> void:
	var menu: MenuList = autofree(MenuList.new())
	add_child(menu)
	menu.sounds = false
	var picked: Array[int] = []
	menu.chosen.connect(func(i: int) -> void: picked.append(i))
	menu.set_rows([func() -> String: return "A", func() -> String: return "B", func() -> String: return "C"] as Array[Callable])
	menu.handle(_action(&"ui_down"))
	menu.handle(_action(&"ui_down"))
	menu.handle(_action(&"ui_down"))
	assert_eq(menu.index, 0, "wraps around")
	menu.handle(_action(&"ui_up"))
	menu.handle(_action(&"ui_accept"))
	assert_eq(picked, [2] as Array[int])
	menu.set_row_enabled(1, false)
	menu.index = 1
	menu.handle(_action(&"ui_accept"))
	assert_eq(picked, [2] as Array[int], "disabled rows can't be chosen")


func test_options_change_and_save_settings() -> void:
	var options: OptionsPanel = autofree(OptionsPanel.new())
	add_child(options)
	options.open()
	options.menu().sounds = false
	options.menu().handle(_action(&"ui_left"))       # music -1
	assert_almost_eq(float(SaveManager.get_setting("music_volume")), 0.7, 0.01)
	options.menu().index = 2
	options.menu().handle(_action(&"ui_right"))      # language
	assert_eq(SaveManager.get_setting("locale"), "en")
	assert_eq(tr("MENU_PLAY"), "PLAY")
	assert_true(FileAccess.file_exists(TEST_SAVE), "saved")


func test_title_menu_starts_a_run() -> void:
	var title: Control = load("res://src/ui/title/title.tscn").instantiate()
	title.change_scene_on_start = false
	add_child_autofree(title)
	watch_signals(EventBus)
	title.menu().sounds = false
	title.menu().index = 1   # GIOCA (row 0 is the quick migration)
	title.menu().handle(_action(&"ui_accept"))
	var select: CharacterSelect = title.get_children().filter(func(n: Node) -> bool: return n is CharacterSelect)[0]
	select.select(1)
	select.choose()
	assert_eq(GameManager.client_skin, &"client_f", "she plays")
	assert_signal_emitted(EventBus, "game_started")
	GameManager.client_skin = &"client"


func test_quick_migration_is_first_and_one_tap() -> void:
	var title: Control = load("res://src/ui/title/title.tscn").instantiate()
	title.change_scene_on_start = false
	add_child_autofree(title)
	watch_signals(EventBus)
	title.menu().sounds = false
	assert_eq(title.menu().index, 0)
	title.menu().handle(_action(&"ui_accept"))
	assert_signal_emitted(EventBus, "game_started", "no character choice in between")
	assert_eq(title.get_children().filter(func(n: Node) -> bool: return n is CharacterSelect).size(), 0)
	GameManager.client_skin = &"client"


func test_title_shows_insert_coin_without_credits() -> void:
	GameManager.config.free_play = false
	var title: Control = load("res://src/ui/title/title.tscn").instantiate()
	title.change_scene_on_start = false
	add_child_autofree(title)
	assert_false(title.menu().visible)
	GameManager.insert_coin()
	assert_true(title.menu().visible)
	GameManager.config.free_play = true
	GameManager.credits = 0


func _level() -> Level:
	var level: Level = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child_autofree(level)
	await wait_physics_frames(2)
	return level


func test_last_life_shows_continue_and_continuing_restores_lives() -> void:
	var level := await _level()
	GameManager.lives = 1
	GameManager.add_score(1234)
	level.player.kill()
	await wait_physics_frames(int(level.player.stats.death_delay * 60) + 5)
	assert_true(level.hud.is_continue_visible())
	assert_true(get_tree().paused)
	assert_true(level.hud.try_continue())
	assert_false(get_tree().paused)
	assert_eq(GameManager.lives, GameManager.config.starting_lives)
	assert_eq(GameManager.score, 0, "arcade continue resets the score")
	assert_false(level.player.is_dead())


func test_continue_countdown_expires_into_game_over() -> void:
	var level := await _level()
	watch_signals(level.hud)
	level.hud.show_continue()
	for i in ContinueScreen.SECONDS + 1:
		level.hud.continue_screen.tick()
	assert_signal_emitted(level.hud, "continue_expired")
	assert_false(level.hud.is_continue_visible())
	await wait_physics_frames(2)
	assert_eq(level.hud.banner_text(), tr("GAME_OVER"))


func test_pause_menu_opens_and_resumes() -> void:
	var level := await _level()
	level.hud.open_pause_menu()
	assert_true(get_tree().paused)
	level.hud.pause_menu().sounds = false
	level.hud.pause_menu().handle(_action(&"ui_accept"))  # RESUME
	assert_false(get_tree().paused)
	assert_false(level.hud.is_pause_menu_open())


func test_store_opens_with_up_and_pauses() -> void:
	var level := await _level()
	var store: Store = level.entities.get_children().filter(func(n: Node) -> bool: return n is Store)[0]
	level.player.global_position = store.global_position + Vector2(0, -1)
	level.player.use_device_input = false
	await wait_physics_frames(4)
	level.player.input.move = Vector2.UP
	await wait_physics_frames(2)
	var ui: StoreUI = get_tree().root.get_children().filter(func(n: Node) -> bool: return n is StoreUI)[0]
	assert_true(get_tree().paused)
	GameManager.add_budget(1000)
	assert_true(ui.buy(StoreUI.ITEM_ORDER.find(&"erp")))
	ui.close()
	assert_false(get_tree().paused)
	assert_eq(level.player.melee_hitbox.damage, level.player.stats.melee_damage + 1)


func test_high_score_goes_to_initials_then_leaderboard() -> void:
	GameManager.score = 99999
	assert_eq(Scenes.after_run(), Scenes.INITIALS)
	assert_eq(GameManager.pending_score, 99999)
	var entry: Control = load("res://src/ui/initials/initials_entry.tscn").instantiate()
	entry.change_scene_when_done = false
	add_child_autofree(entry)
	entry.change_letter(1)       # B
	entry.next()
	entry.change_letter(-1)      # . (wraps backwards)
	entry.next()
	entry.next()                 # A -> confirm
	assert_eq(entry.initials(), "B.A")
	assert_eq(entry.saved_rank, 0)
	assert_eq(SaveManager.get_high_scores()[0], {"initials": "B.A", "score": 99999})
	var board: Control = load("res://src/ui/leaderboard/leaderboard.tscn").instantiate()
	board.change_scene_when_done = false
	add_child_autofree(board)
	assert_eq(board.row_texts().size(), SaveManager.MAX_HIGH_SCORES)
	assert_string_contains(board.row_texts()[0], "B.A")


func test_initials_by_tapping_the_keyboard_and_remembered() -> void:
	GameManager.pending_score = 88888
	var entry: Control = load("res://src/ui/initials/initials_entry.tscn").instantiate()
	entry.change_scene_when_done = false
	add_child_autofree(entry)
	entry.type_char("R")
	entry.type_char("A")
	entry.type_char("X")
	entry.backspace()
	entry.type_char("D")
	assert_eq(entry.initials(), "RAD")
	entry.confirm()
	assert_eq(SaveManager.get_setting("last_initials"), "RAD")
	GameManager.pending_score = 77777
	var again: Control = load("res://src/ui/initials/initials_entry.tscn").instantiate()
	again.change_scene_when_done = false
	add_child_autofree(again)
	assert_eq(again.initials(), "RAD", "pre-filled: one tap on OK")


func test_low_score_skips_initials() -> void:
	GameManager.score = 10
	assert_eq(Scenes.after_run(), Scenes.LEADERBOARD)


func test_attract_demo_runs_without_errors() -> void:
	var demo: Node = load("res://src/ui/attract/attract_demo.tscn").instantiate()
	demo.change_scene_when_done = false
	add_child_autofree(demo)
	await wait_physics_frames(120)
	assert_true(demo.level.player.global_position.x > demo.level.map.cell_bottom_center(demo.level.map.spawn).x,
		"the demo client moves on its own")


func test_how_to_play_screen_builds() -> void:
	var howto: Control = load("res://src/ui/howto/how_to_play.tscn").instantiate()
	howto.change_scene_when_done = false
	add_child_autofree(howto)
	var texts := howto.get_children().filter(func(n: Node) -> bool: return n is Label).map(func(l: Label) -> String: return l.text)
	assert_true(tr("HOWTO_GOAL") in texts)
	for label: Label in howto.get_children().filter(func(n: Node) -> bool: return n is Label):
		assert_lte(label.position.x + label.get_minimum_size().x, 384.0 + 1.0, "'%s' fits on screen" % label.text)


func test_speech_bubbles_stay_on_screen() -> void:
	var anchor := Node2D.new()
	add_child_autofree(anchor)
	anchor.global_position = Vector2(4, 120)  # at the left edge of the screen
	var bubble := SpeechBubble.show_line(anchor, tr("BOSS_ROBERTO_QUOTE"), Vector2.ZERO)
	assert_gte(bubble.global_position.x, 0.0, "not cut on the left")
	assert_lte(bubble.global_position.x + bubble.size.x, UiKit.SCREEN.x, "nor on the right")
