extends GutTest
## MIGRAZIONE IN 90 SECONDI: the map, the restore check, the results and the challenge link.

const LEVEL := preload("res://src/level/migration/migration_level.tscn")
const TEST_SAVE := "user://test_migration_save.json"

var level: MigrationLevel


func before_each() -> void:
	Juice.enabled = false
	GameManager.reset_run()
	SaveManager.save_path = TEST_SAVE
	SaveManager.reset()
	level = LEVEL.instantiate()
	level.end_of_level_side_effects = false
	add_child_autofree(level)
	await wait_physics_frames(2)


func after_each() -> void:
	Juice.enabled = true
	get_tree().paused = false


func after_all() -> void:
	SaveManager.save_path = "user://save.json"
	SaveManager.load_game()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(TEST_SAVE))


func _restore() -> RestoreCheck:
	return level.entities.get_children().filter(func(n: Node) -> bool: return n is RestoreCheck)[0]


func test_ninety_seconds_from_legacy_to_cloud() -> void:
	assert_eq(level.deadline, 90.0)
	assert_eq(level.map.theme_at(2), &"legacy")
	assert_eq(level.map.theme_at(level.map.width - 3), &"radicle")
	assert_gt(GameManager.records_total, 5, "data to carry")


func test_verifying_the_restore_takes_time_and_pays() -> void:
	var check := _restore()
	check.step(check.seconds * 0.5)
	assert_false(level.restore_verified, "half way: not yet")
	var before := GameManager.score
	check.step(check.seconds * 0.6)
	assert_true(level.restore_verified)
	assert_eq(GameManager.score, before + GameManager.config.migration_verify_bonus)


func test_results_tell_the_outcome() -> void:
	level.time_left = 30.0
	GameManager.collect_record()
	var results := level.show_results()
	assert_string_contains(results.text(), "%d%%" % GameManager.records_percent())
	assert_string_contains(results.text(), "60 s")
	assert_string_contains(results.text(), tr("MIGRATION_NO_RESTORE"))
	assert_eq(int(SaveManager.data["migration"]["best"]), GameManager.score)


func test_migration_challenge_link_round_trip() -> void:
	var url := Share.migration_url(4321, "https://example.org/")
	assert_eq(Share.parse_challenge(url.substr(url.find("?"))), {"mode": &"migration", "score": 4321})
