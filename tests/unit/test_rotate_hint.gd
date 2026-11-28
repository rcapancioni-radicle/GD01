extends GutTest
## "Ruota il telefono": portrait pauses the game, landscape resumes it.

var hint: RotateHint


func before_each() -> void:
	hint = RotateHint.new()
	add_child_autofree(hint)
	hint.enabled = true


func after_each() -> void:
	get_tree().paused = false


func test_portrait_pauses_and_landscape_resumes() -> void:
	hint.apply_size(Vector2(390, 844))
	assert_true(hint.visible)
	assert_true(get_tree().paused)
	hint.apply_size(Vector2(844, 390))
	assert_false(hint.visible)
	assert_false(get_tree().paused)


func test_a_pause_by_the_player_is_kept() -> void:
	get_tree().paused = true                      # the pause menu was open
	hint.apply_size(Vector2(390, 844))
	hint.apply_size(Vector2(844, 390))
	assert_true(get_tree().paused, "not ours to resume")


func test_off_on_devices_without_touch() -> void:
	hint.enabled = false
	hint.apply_size(Vector2(390, 844))
	assert_false(hint.visible)
	assert_false(get_tree().paused)
