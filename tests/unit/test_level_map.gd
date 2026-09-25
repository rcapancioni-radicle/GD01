extends GutTest
## LevelMap text format.

const MAP := """; comment line
#.....
#.L==.
#.H..D
#PH^..
######
"""

var map: LevelMap


func before_each() -> void:
	map = LevelMap.parse(MAP)


func test_size_ignores_comments() -> void:
	assert_eq(map.width, 6)
	assert_eq(map.height, 5)
	assert_eq(map.pixel_size(), Vector2(96, 80))


func test_spawn_and_entities() -> void:
	assert_eq(map.spawn, Vector2i(1, 3))
	var chars: Array = map.entities.map(func(e: Dictionary) -> String: return e["char"])
	assert_eq(chars, ["D", "^"])


func test_floor_and_wall_variants() -> void:
	assert_eq(map.tile_for(Vector2i(0, 0)), LevelMap.TILE_FLOOR_A, "exposed top")
	assert_eq(map.tile_for(Vector2i(0, 1)), LevelMap.TILE_WALL_A, "solid above")
	assert_eq(map.tile_for(Vector2i(3, 4)), LevelMap.TILE_FLOOR_A)
	assert_eq(map.tile_for(Vector2i(1, 0)), LevelMap.NO_TILE)


func test_platform_ladder_cell_draws_platform() -> void:
	assert_eq(map.tile_for(Vector2i(2, 1)), LevelMap.TILE_PLATFORM_A)
	assert_true(map.is_ladder(Vector2i(2, 1)))


func test_ladder_rects_merge_vertical_runs() -> void:
	assert_eq(map.ladder_rects(), [Rect2i(2, 1, 1, 3)] as Array[Rect2i])
	assert_eq(map.cells_to_world(Rect2i(2, 1, 1, 3)), Rect2(32, 16, 16, 48))


func test_out_of_bounds_is_empty() -> void:
	assert_eq(map.char_at(Vector2i(-1, 0)), LevelMap.EMPTY)
	assert_false(map.is_solid(Vector2i(100, 100)))


func test_cell_bottom_center() -> void:
	assert_eq(map.cell_bottom_center(Vector2i(1, 3)), Vector2(24, 64))


func test_sandbox_map_is_valid() -> void:
	var sandbox := LevelMap.load_file("res://src/data/levels/sandbox.txt")
	assert_ne(sandbox.spawn, Vector2i(-1, -1), "has a spawn")
	assert_eq(sandbox.ladder_rects().size(), 2)
	for entity in sandbox.entities:
		assert_true(entity["char"] in ["D", "^", "m", "c", "x", "$", "*", "+"], "known entity %s" % entity["char"])
