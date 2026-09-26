extends GutTest
## SaveManager persistence and high score table.

const TEST_PATH := "user://test_save.json"

var sm: Node


func _new_manager() -> Node:
	var manager: Node = load("res://src/autoload/save_manager.gd").new()
	manager.save_path = TEST_PATH
	return manager


func _write_raw(text: String) -> void:
	var file := FileAccess.open(TEST_PATH, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func before_each() -> void:
	sm = _new_manager()
	sm.reset()


func after_each() -> void:
	sm.reset()
	sm.free()


func test_default_table_has_partners_tied_on_top() -> void:
	var table: Array = sm.get_high_scores()
	assert_eq(table.size(), sm.MAX_HIGH_SCORES)
	assert_eq(table[0]["initials"], "DEV")
	assert_eq(table[1]["initials"], "COM")
	assert_eq(table[0]["score"], table[1]["score"])


func test_add_high_score_inserts_in_order() -> void:
	var rank: int = sm.add_high_score("cli", 45000)
	assert_eq(rank, 2)
	assert_eq(sm.get_high_scores()[2], {"initials": "CLI", "score": 45000})
	assert_eq(sm.get_high_scores().size(), sm.MAX_HIGH_SCORES)


func test_tie_goes_below_existing_entry() -> void:
	assert_eq(sm.add_high_score("NEW", 50000), 2)


func test_low_score_does_not_qualify() -> void:
	assert_false(sm.is_high_score(100))
	assert_eq(sm.add_high_score("LOW", 100), -1)


func test_initials_are_normalized() -> void:
	sm.add_high_score("abcdef", 99999)
	assert_eq(sm.get_high_scores()[0]["initials"], "ABC")
	sm.add_high_score("x", 99998)
	assert_eq(sm.get_high_scores()[1]["initials"], "X  ")


func test_save_and_load_roundtrip() -> void:
	sm.add_high_score("CLI", 60000)
	sm.set_setting("music_volume", 0.25)
	assert_true(sm.save_game())
	var other := _new_manager()
	other.load_game()
	assert_eq(other.top_score(), 60000)
	assert_typeof(other.top_score(), TYPE_INT)
	assert_almost_eq(float(other.get_setting("music_volume")), 0.25, 0.001)
	other.free()


func test_corrupted_file_falls_back_to_defaults() -> void:
	_write_raw("{ this is not json")
	sm.load_game()
	assert_eq(sm.get_high_scores(), sm.default_data()["high_scores"])


func test_partial_file_keeps_defaults_for_missing_keys() -> void:
	_write_raw('{"settings": {"music_volume": 0.3}, "progress": {"max_level": 2}}')
	sm.load_game()
	assert_almost_eq(float(sm.get_setting("music_volume")), 0.3, 0.001)
	assert_eq(sm.get_setting("sfx_volume"), 1.0)
	assert_eq(sm.data["progress"]["max_level"], 2)
	assert_typeof(sm.data["progress"]["max_level"], TYPE_INT)
	assert_eq(sm.get_high_scores().size(), sm.MAX_HIGH_SCORES)
