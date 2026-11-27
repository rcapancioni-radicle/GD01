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


const THEMED := """@name TEST_LEVEL
@deadline 120
@theme lobby 0
@theme archive 3
@spawner 4 1 m 5 2
#.....
#.=.=.
######
"""


func test_directives() -> void:
	var themed := LevelMap.parse(THEMED)
	assert_eq(themed.height, 3, "directives are not rows")
	assert_eq(themed.directive_value("deadline"), "120")
	assert_eq(themed.directive_value("missing", "x"), "x")
	var spawners := themed.directives_named("spawner")
	assert_eq(spawners.size(), 1)
	assert_eq(Array(spawners[0]), ["spawner", "4", "1", "m", "5", "2"])


func test_themes_pick_tiles_by_column() -> void:
	var themed := LevelMap.parse(THEMED)
	assert_eq(themed.theme_at(0), &"lobby")
	assert_eq(themed.theme_at(3), &"archive")
	assert_eq(themed.tile_for(Vector2i(0, 0)), LevelMap.TILE_FLOOR_LOBBY)
	assert_eq(themed.base_tile_for(Vector2i(4, 2)), LevelMap.TILE_FLOOR_ARCHIVE)
	assert_eq(themed.tile_for(Vector2i(2, 1)), LevelMap.TILE_PLATFORM_A, "lobby desk")
	assert_eq(themed.base_tile_for(Vector2i(4, 1)), LevelMap.TILE_SHELF, "archive shelf")
	assert_has(LevelMap.VARIANTS[LevelMap.TILE_SHELF], themed.tile_for(Vector2i(4, 1)))


func test_variants_are_stable_and_used() -> void:
	var seen := {}
	var previous := LevelMap.NO_TILE
	for x in 64:
		var cell := Vector2i(x, 7)
		var pick := LevelMap.variant_at(LevelMap.TILE_SHELF, cell)
		assert_eq(pick, LevelMap.variant_at(LevelMap.TILE_SHELF, cell), "same cell, same tile")
		if pick != LevelMap.TILE_SHELF:
			assert_ne(pick, previous, "no twin rare variants side by side (x=%d)" % x)
		seen[pick] = true
		previous = pick
	assert_eq(seen.size(), 3, "every shelf variant shows up on a long run")


func test_variant_tiles_share_the_collision_of_their_base() -> void:
	var tileset: TileSet = load("res://assets/tiles/office_tileset.tres")
	var source: TileSetAtlasSource = tileset.get_source(0)
	for base: Vector2i in LevelMap.VARIANTS:
		var base_data := source.get_tile_data(base, 0)
		for variant: Vector2i in LevelMap.VARIANTS[base]:
			var data := source.get_tile_data(variant, 0)
			assert_not_null(data, "variant %s is in the tileset" % variant)
			for layer in 2:
				assert_eq(data.get_collision_polygons_count(layer), base_data.get_collision_polygons_count(layer))
				if base_data.get_collision_polygons_count(layer) > 0:
					assert_eq(data.get_collision_polygon_points(layer, 0), base_data.get_collision_polygon_points(layer, 0))
					assert_eq(data.is_collision_polygon_one_way(layer, 0), base_data.is_collision_polygon_one_way(layer, 0))


func test_theme_spans_cover_the_map() -> void:
	var themed := LevelMap.parse(THEMED)
	assert_eq(themed.theme_spans(), [
		{"name": &"lobby", "from": 0, "to": 3},
		{"name": &"archive", "from": 3, "to": 6},
	])
	assert_eq(map.theme_spans(), [{"name": LevelMap.DEFAULT_THEME, "from": 0, "to": map.width}])


func test_no_theme_means_classic_tiles() -> void:
	assert_eq(map.theme_at(0), LevelMap.DEFAULT_THEME)


func test_level_1_map() -> void:
	var level := LevelMap.load_file("res://src/data/levels/level_1.txt")
	assert_eq(level.height, 15)
	assert_eq(int(level.directive_value("deadline")), 300)
	assert_eq(level.theme_at(level.spawn.x), &"lobby")
	assert_eq(level.theme_at(level.width - 1), &"radicle")
	var chars: Array = level.entities.map(func(e: Dictionary) -> String: return e["char"])
	for required in ["K", "C", "k", "E", "1", "2", "3", "4"]:
		assert_true(required in chars, "level 1 has %s" % required)
