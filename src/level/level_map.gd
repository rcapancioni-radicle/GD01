class_name LevelMap
extends RefCounted
## Plain-text level format (one character per 16x16 cell), easy to edit by
## hand or by an agent. Lines starting with ";" are comments, lines starting
## with "@" are directives.
##
##   .  empty                 #  solid (themed)           %  solid, Radicle
##   =  platform (themed)     -  platform, Radicle rack   H  ladder
##   L  platform + ladder     l  Radicle rack + ladder    B  cardboard boxes (solid)
##   g  glass partition (decoration)                      r  roots (decoration)
##   P  player spawn
##   any other character is an entity, spawned by Level.entity_scenes (e.g. D, ^)
##
## Directives:
##   @name <translation key>            @deadline <seconds>
##   @theme <lobby|office|archive|legacy|radicle|datacenter|sales|warehouse> <first column>
##   @arena <first col> <last col>      boss arena (the boss entity stands inside)
##   @spawner <col> <row> <entity char> <interval s> <max alive>

const TILE_SIZE := 16
const EMPTY := "."
const SPAWN := "P"
const SOLID_CHARS := "#%B"
const LADDER_CHARS := "HLl"
## Characters drawn as tiles (everything else except EMPTY/SPAWN is an entity).
const TILE_CHARS := "#%=-HLlrBg"

# Atlas coordinates in assets/tiles/office_tiles.png
const TILE_FLOOR_A := Vector2i(0, 0)
const TILE_WALL_A := Vector2i(1, 0)
const TILE_PLATFORM_A := Vector2i(2, 0)
const TILE_LADDER := Vector2i(3, 0)
const TILE_FLOOR_B := Vector2i(4, 0)
const TILE_WALL_B := Vector2i(5, 0)
const TILE_PLATFORM_B := Vector2i(6, 0)
const TILE_ROOT := Vector2i(7, 0)
const TILE_FLOOR_LOBBY := Vector2i(0, 1)
const TILE_WALL_LOBBY := Vector2i(1, 1)
const TILE_SHELF := Vector2i(2, 1)
const TILE_BOXES := Vector2i(3, 1)
const TILE_FLOOR_ARCHIVE := Vector2i(4, 1)
const TILE_WALL_ARCHIVE := Vector2i(5, 1)
const TILE_FLOOR_OFFICE := Vector2i(6, 1)
const TILE_GLASS := Vector2i(7, 1)
const TILE_FLOOR_WAREHOUSE := Vector2i(0, 2)
const TILE_WALL_WAREHOUSE := Vector2i(1, 2)
const TILE_RACK := Vector2i(2, 2)
const TILE_SHELF_BOXES := Vector2i(3, 2)
const TILE_SHELF_GAP := Vector2i(4, 2)
const TILE_FLOOR_ARCHIVE_DRAIN := Vector2i(5, 2)
const TILE_FLOOR_ARCHIVE_STAIN := Vector2i(6, 2)
const TILE_FLOOR_LEGACY := Vector2i(7, 2)
const TILE_WALL_LEGACY := Vector2i(0, 3)
const TILE_GIRDER := Vector2i(1, 3)
const TILE_FLOOR_LEGACY_GRATE := Vector2i(2, 3)
const TILE_LADDER_LEGACY := Vector2i(3, 3)
const NO_TILE := Vector2i(-1, -1)

## Look-alike variants of a tile (same collision), picked per cell so long runs of
## floor and shelving don't repeat one module. The base tile is listed again to keep
## it the most common.
const VARIANTS := {
	TILE_SHELF: [TILE_SHELF, TILE_SHELF, TILE_SHELF_BOXES, TILE_SHELF_GAP],
	TILE_FLOOR_ARCHIVE: [TILE_FLOOR_ARCHIVE, TILE_FLOOR_ARCHIVE, TILE_FLOOR_ARCHIVE, TILE_FLOOR_ARCHIVE,
		TILE_FLOOR_ARCHIVE_DRAIN, TILE_FLOOR_ARCHIVE_STAIN],
	TILE_FLOOR_LEGACY: [TILE_FLOOR_LEGACY, TILE_FLOOR_LEGACY, TILE_FLOOR_LEGACY, TILE_FLOOR_LEGACY_GRATE],
}

## Theme without @theme directives (the sandbox): the original zone A tiles.
const DEFAULT_THEME := &"classic"
const THEME_TILES := {
	&"classic": {"floor": TILE_FLOOR_A, "wall": TILE_WALL_A, "platform": TILE_PLATFORM_A},
	&"lobby": {"floor": TILE_FLOOR_LOBBY, "wall": TILE_WALL_LOBBY, "platform": TILE_PLATFORM_A},
	&"office": {"floor": TILE_FLOOR_OFFICE, "wall": TILE_WALL_A, "platform": TILE_PLATFORM_A},
	&"archive": {"floor": TILE_FLOOR_ARCHIVE, "wall": TILE_WALL_ARCHIVE, "platform": TILE_SHELF},
	&"radicle": {"floor": TILE_FLOOR_B, "wall": TILE_WALL_B, "platform": TILE_PLATFORM_B},
	&"datacenter": {"floor": TILE_FLOOR_B, "wall": TILE_WALL_B, "platform": TILE_PLATFORM_B},
	&"sales": {"floor": TILE_FLOOR_LOBBY, "wall": TILE_WALL_LOBBY, "platform": TILE_PLATFORM_A},
	&"warehouse": {"floor": TILE_FLOOR_WAREHOUSE, "wall": TILE_WALL_WAREHOUSE, "platform": TILE_RACK},
	&"legacy": {"floor": TILE_FLOOR_LEGACY, "wall": TILE_WALL_LEGACY, "platform": TILE_GIRDER,
		"ladder": TILE_LADDER_LEGACY},
}

var rows: PackedStringArray = []
var width: int = 0
var height: int = 0
var spawn: Vector2i = Vector2i(-1, -1)
## [{ "char": String, "cell": Vector2i }]
var entities: Array[Dictionary] = []
## Raw directives: each is the list of whitespace-separated tokens after "@".
var directives: Array[PackedStringArray] = []
## Theme changes sorted by column: [{ "name": StringName, "from": int }]
var themes: Array[Dictionary] = []


static func load_file(path: String) -> LevelMap:
	return parse(FileAccess.get_file_as_string(path))


static func parse(text: String) -> LevelMap:
	var map := LevelMap.new()
	for line in text.split("\n"):
		line = line.strip_edges(false, true)
		if line.begins_with(";"):
			continue
		if line.begins_with("@"):
			map.directives.append(line.substr(1).split(" ", false))
			continue
		map.rows.append(line)
	while not map.rows.is_empty() and map.rows[-1].strip_edges() == "":
		map.rows.remove_at(map.rows.size() - 1)
	map.height = map.rows.size()
	for row in map.rows:
		map.width = maxi(map.width, row.length())
	for y in map.height:
		map.rows[y] = map.rows[y].rpad(map.width, EMPTY)
		for x in map.width:
			var ch := map.rows[y][x]
			if ch == SPAWN:
				map.spawn = Vector2i(x, y)
			elif ch != EMPTY and ch != " " and not TILE_CHARS.contains(ch):
				map.entities.append({"char": ch, "cell": Vector2i(x, y)})
	for d in map.directives_named("theme"):
		map.themes.append({"name": StringName(d[1]), "from": int(d[2])})
	map.themes.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["from"] < b["from"])
	return map


## All directives with the given key (tokens include the key at index 0).
func directives_named(key: String) -> Array[PackedStringArray]:
	var result: Array[PackedStringArray] = []
	for d in directives:
		if d.size() > 0 and d[0] == key:
			result.append(d)
	return result


## Value of the first `@key value` directive, or `fallback`.
func directive_value(key: String, fallback: String = "") -> String:
	var found := directives_named(key)
	return found[0][1] if not found.is_empty() and found[0].size() > 1 else fallback


## Column ranges of each theme, left to right: [{ "name", "from", "to" }] with `to`
## exclusive. Columns before the first @theme belong to DEFAULT_THEME.
func theme_spans() -> Array[Dictionary]:
	var spans: Array[Dictionary] = []
	var starts: Array[Dictionary] = themes.duplicate()
	if starts.is_empty() or starts[0]["from"] > 0:
		starts.push_front({"name": DEFAULT_THEME, "from": 0})
	for i in starts.size():
		var to: int = starts[i + 1]["from"] if i + 1 < starts.size() else width
		if to > starts[i]["from"]:
			spans.append({"name": starts[i]["name"], "from": starts[i]["from"], "to": to})
	return spans


func theme_at(column: int) -> StringName:
	var current := DEFAULT_THEME
	for t in themes:
		if column >= t["from"]:
			current = t["name"]
	return current


func char_at(cell: Vector2i) -> String:
	if cell.x < 0 or cell.y < 0 or cell.x >= width or cell.y >= height:
		return EMPTY
	return rows[cell.y][cell.x]


func is_solid(cell: Vector2i) -> bool:
	return SOLID_CHARS.contains(char_at(cell))


func is_ladder(cell: Vector2i) -> bool:
	return LADDER_CHARS.contains(char_at(cell))


## Tile to draw at `cell` (NO_TILE if none), with its look-alike variant (see VARIANTS).
func tile_for(cell: Vector2i) -> Vector2i:
	var base := base_tile_for(cell)
	if not VARIANTS.has(base):
		return base
	return variant_at(base, cell)


## Variant of `base` at `cell`. A rare variant (not the first of the family) never
## sits next to the same one on its left, so the details don't line up.
static func variant_at(base: Vector2i, cell: Vector2i) -> Vector2i:
	var family: Array = VARIANTS[base]
	var pick: Vector2i = family[cell_hash(cell) % family.size()]
	var left: Vector2i = family[cell_hash(cell + Vector2i.LEFT) % family.size()]
	return family[0] if pick != family[0] and pick == left else pick


## Stable pseudo-random number for a cell (same map, same look).
static func cell_hash(cell: Vector2i) -> int:
	var h := cell.x * 374761393 + cell.y * 668265263
	h = (h ^ (h >> 13)) * 1274126177
	return absi(h ^ (h >> 16))


## Tile family of `cell` before variants. Solid cells use the floor tile when
## exposed on top, the wall tile otherwise.
func base_tile_for(cell: Vector2i) -> Vector2i:
	var above := cell + Vector2i.UP
	var tiles: Dictionary = THEME_TILES.get(theme_at(cell.x), THEME_TILES[DEFAULT_THEME])
	match char_at(cell):
		"#":
			return tiles["wall"] if is_solid(above) else tiles["floor"]
		"%":
			return TILE_WALL_B if is_solid(above) else TILE_FLOOR_B
		"=", "L":
			return tiles["platform"]
		"-", "l":
			return TILE_PLATFORM_B
		"B":
			return TILE_BOXES
		"g":
			return TILE_GLASS
		"H":
			return tiles.get("ladder", TILE_LADDER)
		"r":
			return TILE_ROOT
	return NO_TILE


## Vertical runs of ladder cells, in cell coordinates.
func ladder_rects() -> Array[Rect2i]:
	var result: Array[Rect2i] = []
	for x in width:
		var start := -1
		for y in height + 1:
			var here := y < height and is_ladder(Vector2i(x, y))
			if here and start == -1:
				start = y
			elif not here and start != -1:
				result.append(Rect2i(x, start, 1, y - start))
				start = -1
	return result


func pixel_size() -> Vector2:
	return Vector2(width, height) * TILE_SIZE


## World position of the bottom-center of a cell (where feet stand).
func cell_bottom_center(cell: Vector2i) -> Vector2:
	return Vector2((cell.x + 0.5) * TILE_SIZE, (cell.y + 1) * TILE_SIZE)


func cells_to_world(rect: Rect2i) -> Rect2:
	return Rect2(Vector2(rect.position) * TILE_SIZE, Vector2(rect.size) * TILE_SIZE)
