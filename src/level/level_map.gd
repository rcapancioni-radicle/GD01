class_name LevelMap
extends RefCounted
## Plain-text level format (one character per 16x16 cell), easy to edit by
## hand or by an agent. Lines starting with ";" are comments.
##
##   .  empty                 #  solid, zone A (office)   %  solid, zone B (Radicle)
##   =  platform A (one-way)  -  platform B (one-way)     H  ladder
##   L  platform A + ladder   l  platform B + ladder      r  roots (decoration)
##   P  player spawn
##   any other character is an entity, spawned by Level.entity_scenes (e.g. D, ^)

const TILE_SIZE := 16
const EMPTY := "."
const SPAWN := "P"
const SOLID_CHARS := "#%"
const LADDER_CHARS := "HLl"
## Characters drawn as tiles (everything else except EMPTY/SPAWN is an entity).
const TILE_CHARS := "#%=-HLlr"

# Atlas coordinates in assets/tiles/office_tiles.png
const TILE_FLOOR_A := Vector2i(0, 0)
const TILE_WALL_A := Vector2i(1, 0)
const TILE_PLATFORM_A := Vector2i(2, 0)
const TILE_LADDER := Vector2i(3, 0)
const TILE_FLOOR_B := Vector2i(4, 0)
const TILE_WALL_B := Vector2i(5, 0)
const TILE_PLATFORM_B := Vector2i(6, 0)
const TILE_ROOT := Vector2i(7, 0)
const NO_TILE := Vector2i(-1, -1)

var rows: PackedStringArray = []
var width: int = 0
var height: int = 0
var spawn: Vector2i = Vector2i(-1, -1)
## [{ "char": String, "cell": Vector2i }]
var entities: Array[Dictionary] = []


static func load_file(path: String) -> LevelMap:
	return parse(FileAccess.get_file_as_string(path))


static func parse(text: String) -> LevelMap:
	var map := LevelMap.new()
	for line in text.split("\n"):
		line = line.strip_edges(false, true)
		if line.begins_with(";"):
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
	return map


func char_at(cell: Vector2i) -> String:
	if cell.x < 0 or cell.y < 0 or cell.x >= width or cell.y >= height:
		return EMPTY
	return rows[cell.y][cell.x]


func is_solid(cell: Vector2i) -> bool:
	return SOLID_CHARS.contains(char_at(cell))


func is_ladder(cell: Vector2i) -> bool:
	return LADDER_CHARS.contains(char_at(cell))


## Tile to draw at `cell` (NO_TILE if none). Solid cells use the floor
## variant when exposed on top, the wall variant otherwise.
func tile_for(cell: Vector2i) -> Vector2i:
	var above := cell + Vector2i.UP
	match char_at(cell):
		"#":
			return TILE_WALL_A if is_solid(above) else TILE_FLOOR_A
		"%":
			return TILE_WALL_B if is_solid(above) else TILE_FLOOR_B
		"=", "L":
			return TILE_PLATFORM_A
		"-", "l":
			return TILE_PLATFORM_B
		"H":
			return TILE_LADDER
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
