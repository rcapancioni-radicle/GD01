extends GutTest
## EnemyData drop tables and the real enemy resources.


func _entry(kind: StringName, chance: float, count: int) -> DropEntry:
	var entry := DropEntry.new()
	entry.kind = kind
	entry.chance = chance
	entry.count = count
	return entry


func test_guaranteed_drops_always_roll() -> void:
	var data := EnemyData.new()
	data.drops = [_entry(&"budget", 1.0, 2), _entry(&"patch", 0.0, 1)] as Array[DropEntry]
	var rng := RandomNumberGenerator.new()
	for i in 20:
		assert_eq(data.roll_drops(rng), [&"budget", &"budget"] as Array[StringName])


func test_chance_is_respected_on_average() -> void:
	var data := EnemyData.new()
	data.drops = [_entry(&"patch", 0.25, 1)] as Array[DropEntry]
	var rng := RandomNumberGenerator.new()
	rng.seed = 42
	var hits := 0
	for i in 2000:
		hits += data.roll_drops(rng).size()
	assert_between(hits, 400, 600)


func test_guaranteed_records_count_only_certain_records() -> void:
	var data := EnemyData.new()
	data.drops = [_entry(&"record", 1.0, 2), _entry(&"record", 0.5, 1), _entry(&"budget", 1.0, 3)] as Array[DropEntry]
	assert_eq(data.guaranteed_records(), 2)


func test_enemy_resources_load_and_reference_existing_sprites() -> void:
	for id in ["micromanager", "manager_in_call", "excel_keeper", "legacy_keeper"]:
		var data := load("res://src/data/enemies/%s.tres" % id) as EnemyData
		assert_not_null(data, id)
		assert_eq(String(data.id), id)
		assert_true(SpriteSheets.has_sheet(data.sprite_id), "%s sprite" % id)
		assert_ne(tr(data.bubble_key), data.bubble_key, "%s bubble is translated" % id)
		for entry in data.drops:
			assert_true(Pickup.SCENES.has(entry.kind), "%s drops a known pickup" % id)
