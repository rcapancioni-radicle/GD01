class_name Level
extends Node2D
## Base level: builds tiles, ladders and entities from a LevelMap text file,
## places the player, sets camera limits and handles death/respawn.

const TITLE_SCENE := "res://src/ui/title/title.tscn"

@export var level_id: StringName = &"level"
@export_file("*.txt") var map_path: String
## Map character -> PackedScene spawned at that cell (feet on the cell bottom).
@export var entity_scenes: Dictionary = {}
## Falling this far below the map kills the player.
@export var kill_margin: float = 48.0

var map: LevelMap
var spawn_point: Vector2

@onready var tiles: TileMapLayer = %Tiles
@onready var ladders: Node2D = %Ladders
@onready var entities: Node2D = %Entities
@onready var projectiles: Node2D = %Projectiles
@onready var effects: Node2D = %Effects
@onready var player: Player = %Player
@onready var hud: Hud = %HUD


func _ready() -> void:
	effects.add_to_group(&"fx_layer")
	map = LevelMap.load_file(map_path)
	_build_tiles()
	_build_ladders()
	_spawn_entities()
	GameManager.set_records_total(count_records())
	spawn_point = map.cell_bottom_center(map.spawn)
	player.global_position = spawn_point
	player.projectile_parent = projectiles
	player.died.connect(_on_player_died)
	_set_camera_limits(player.get_node("Camera") as Camera2D)
	hud.bind_player(player)
	EventBus.level_started.emit(level_id)


func _physics_process(_delta: float) -> void:
	if player.global_position.y > map.pixel_size().y + kill_margin and not player.is_dead():
		player.kill()


func _build_tiles() -> void:
	tiles.clear()
	for y in map.height:
		for x in map.width:
			var cell := Vector2i(x, y)
			var atlas := map.tile_for(cell)
			if atlas != LevelMap.NO_TILE:
				tiles.set_cell(cell, 0, atlas)


func _build_ladders() -> void:
	for rect in map.ladder_rects():
		var ladder := Ladder.new()
		ladders.add_child(ladder)
		ladder.setup(map.cells_to_world(rect))


func _spawn_entities() -> void:
	for entity in map.entities:
		var scene: PackedScene = entity_scenes.get(entity["char"])
		if scene == null:
			push_warning("Level %s: no scene for entity '%s'" % [level_id, entity["char"]])
			continue
		var node := scene.instantiate() as Node2D
		# Position before entering the tree: enemies remember their spawn point in _ready.
		node.position = entities.to_local(map.cell_bottom_center(entity["cell"]))
		entities.add_child(node)


## Records available in the level: placed ones plus guaranteed enemy drops.
func count_records() -> int:
	var total := 0
	for node in entities.get_children():
		if node is Pickup and (node as Pickup).kind == &"record":
			total += 1
		elif node is Enemy:
			total += (node as Enemy).data.guaranteed_records()
	return total


func _set_camera_limits(camera: Camera2D) -> void:
	var size := map.pixel_size()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(size.x)
	camera.limit_bottom = int(size.y)
	camera.reset_smoothing()


func _on_player_died() -> void:
	if GameManager.lose_life():
		SceneLoader.change_scene(TITLE_SCENE)
	else:
		player.respawn(spawn_point)
