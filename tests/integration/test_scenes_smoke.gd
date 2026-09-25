extends GutTest
## Smoke tests: every UI scene instantiates cleanly and wires its nodes.


func test_boot_scene_instantiates() -> void:
	var boot: Control = add_child_autofree(load("res://src/ui/boot/boot.tscn").instantiate())
	assert_not_null(boot.get_node("%Logo").texture)
	assert_ne(boot.get_node("%Caption").text, "")


func test_title_scene_shows_peers_and_starts_a_run() -> void:
	var title: Control = load("res://src/ui/title/title.tscn").instantiate()
	title.change_scene_on_start = false
	add_child_autofree(title)
	var angelo: AnimatedSprite2D = title.get_node("%Angelo")
	var roberto: AnimatedSprite2D = title.get_node("%Roberto")
	assert_eq(angelo.animation, &"idle")
	assert_eq(roberto.animation, &"idle")
	# Peers: same distance from the screen center.
	assert_eq(192.0 - angelo.position.x, roberto.position.x - 192.0)
	assert_ne(title.get_node("%Prompt").text, "")
	watch_signals(EventBus)
	title._start_run(&"client")
	assert_signal_emitted(EventBus, "game_started")


func test_sandbox_builds_from_its_map() -> void:
	var level: Level = add_child_autofree(load("res://src/level/sandbox/sandbox.tscn").instantiate())
	assert_eq(level.get_node("%Ladders").get_child_count(), 2)
	assert_eq(level.get_node("%Entities").get_child_count(), level.map.entities.size())
	assert_gt(level.get_node("%Tiles").get_used_cells().size(), 100)
	assert_eq(level.player.global_position, level.spawn_point)
