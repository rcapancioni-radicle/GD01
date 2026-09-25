extends GutTest
## Smoke tests: every UI scene instantiates cleanly and wires its nodes.


func test_boot_scene_instantiates() -> void:
	var boot: Control = add_child_autofree(load("res://src/ui/boot/boot.tscn").instantiate())
	assert_not_null(boot.get_node("%Logo").texture)
	assert_ne(boot.get_node("%Caption").text, "")


func test_title_scene_shows_peers_and_starts_a_run() -> void:
	var title: Control = add_child_autofree(load("res://src/ui/title/title.tscn").instantiate())
	var angelo: AnimatedSprite2D = title.get_node("%Angelo")
	var roberto: AnimatedSprite2D = title.get_node("%Roberto")
	assert_eq(angelo.animation, &"idle")
	assert_eq(roberto.animation, &"idle")
	# Peers: same distance from the screen center.
	assert_eq(192.0 - angelo.position.x, roberto.position.x - 192.0)
	assert_ne(title.get_node("%Prompt").text, "")
	watch_signals(EventBus)
	title._try_start()
	assert_signal_emitted(EventBus, "game_started")
	assert_true(title.get_node("%Message").visible)
