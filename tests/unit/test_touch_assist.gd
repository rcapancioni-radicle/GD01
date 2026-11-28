extends GutTest
## Help for touchscreen play: slower enemy projectiles, easier parry, homing cards.

var _was: bool


func before_each() -> void:
	_was = GameManager.touch_mode


func after_each() -> void:
	GameManager.touch_mode = _was


func test_off_without_touch() -> void:
	GameManager.touch_mode = false
	var stats := PlayerStats.new()
	assert_eq(GameManager.enemy_projectile_time_scale(), 1.0)
	assert_eq(GameManager.parry_window(stats), stats.parry_window)
	assert_eq(GameManager.parry_rest(stats), stats.parry_rest)
	assert_eq(GameManager.homing_cards(), GameManager.has_upgrade(&"crm"))


func test_on_touch() -> void:
	GameManager.touch_mode = true
	var assist := GameManager.touch_assist
	var stats := PlayerStats.new()
	assert_lt(GameManager.enemy_projectile_time_scale(), 1.0, "enemy projectiles slower")
	assert_gte(GameManager.parry_window(stats), stats.parry_window, "a wider parry window")
	assert_eq(GameManager.parry_rest(stats), assist.parry_rest)
	assert_true(GameManager.homing_cards(), "cards seek the managers, also above")


func test_slower_projectile_keeps_its_path() -> void:
	var sheets: Array[ExcelSheet] = []
	for touch in [false, true]:
		GameManager.touch_mode = touch
		var sheet: ExcelSheet = autofree(load("res://src/actors/projectiles/excel_sheet.tscn").instantiate())
		sheet.velocity = Vector2(130, -140)
		sheets.append(sheet)
	# Same simulated time: the touch sheet has covered less of the same arc.
	GameManager.touch_mode = false
	for i in 20:
		sheets[0]._physics_process(1.0 / 60.0)
	GameManager.touch_mode = true
	for i in 20:
		sheets[1]._physics_process(1.0 / 60.0)
	assert_lt(sheets[1].position.x, sheets[0].position.x, "slower")
	GameManager.touch_mode = true
	var steps := int(round(20.0 / GameManager.enemy_projectile_time_scale()))
	var again: ExcelSheet = autofree(load("res://src/actors/projectiles/excel_sheet.tscn").instantiate())
	again.velocity = Vector2(130, -140)
	for i in steps:
		again._physics_process(1.0 / 60.0)
	assert_almost_eq(again.position.x, sheets[0].position.x, 2.0, "same arc, just later")
	assert_almost_eq(again.position.y, sheets[0].position.y, 2.0)
