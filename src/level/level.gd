class_name Level
extends Node2D
## Base level: builds tiles, ladders and entities from a LevelMap text file,
## places the player, sets camera limits and runs the level rules: themes
## (ambient light + backdrop), deadline, COMMIT checkpoints / ROLLBACK,
## spawners and the end-of-level tally.

const ROOTS_GLOW := preload("res://src/level/entities/roots_glow.tscn")
const THEME_FADE := 0.6
const TALLY_SECONDS := 7.0
const GAME_OVER_SECONDS := 3.0
const STORE_EXTENSION := 60.0
const DEADLINE_TICK_FROM := 10
## Look of each theme: ambient light (CanvasModulate), backdrop layer, music.
const THEME_LOOK := {
	&"classic": {"ambient": Color(1, 1, 1), "backdrop": &"", "music": &"zone_a"},
	&"lobby": {"ambient": Color(0.66, 0.7, 0.84), "backdrop": &"WindowsOffice", "music": &"zone_a"},
	&"office": {"ambient": Color(0.58, 0.62, 0.78), "backdrop": &"WindowsOffice", "music": &"zone_a"},
	&"archive": {"ambient": Color(0.4, 0.4, 0.47), "backdrop": &"WallArchive", "music": &"zone_a"},
	&"radicle": {"ambient": Color(0.52, 0.52, 0.64), "backdrop": &"WallRadicle", "music": &"radicle"},
}
## Tally bonuses.
const TIME_BONUS := 10
const DATA_BONUS := 50
const ICON_BONUS := 1000

@export var level_id: StringName = &"level"
@export_file("*.txt") var map_path: String
## Map character -> PackedScene spawned at that cell (feet on the cell bottom).
@export var entity_scenes: Dictionary = {}
## Falling this far below the map kills the player.
@export var kill_margin: float = 48.0
## Disabled by tests: they must not change scene or write the save file.
@export var end_of_level_side_effects: bool = true

var map: LevelMap
var spawn_point: Vector2
var theme_name: StringName = &""
## Deadline in seconds (0 = no deadline) and time left.
var deadline: float = 0.0
var time_left: float = 0.0
var completed: bool = false
var icons_total: int = 0

var _last_shown_second: int = -1
var _theme_tween: Tween

@onready var tiles: TileMapLayer = %Tiles
@onready var ladders: Node2D = %Ladders
@onready var entities: Node2D = %Entities
@onready var projectiles: Node2D = %Projectiles
@onready var effects: Node2D = %Effects
@onready var player: Player = %Player
@onready var hud: Hud = %HUD
@onready var ambient: CanvasModulate = get_node_or_null("%Ambient")
@onready var backdrops: Node = get_node_or_null("%Backdrops")


func _ready() -> void:
	effects.add_to_group(&"fx_layer")
	map = LevelMap.load_file(map_path)
	_build_tiles()
	_build_ladders()
	_spawn_entities()
	_build_spawners()
	GameManager.set_records_total(count_records())
	spawn_point = map.cell_bottom_center(map.spawn)
	player.global_position = spawn_point
	player.projectile_parent = projectiles
	player.died.connect(_on_player_died)
	_set_camera_limits(player.get_node("Camera") as Camera2D)
	hud.bind_player(player)
	deadline = float(map.directive_value("deadline", "0"))
	time_left = deadline
	hud.set_deadline_visible(deadline > 0.0)
	EventBus.deadline_extended.connect(_on_deadline_extended)
	EventBus.upgrade_bought.connect(_on_upgrade_bought)
	hud.continue_chosen.connect(_on_continue_chosen)
	hud.continue_expired.connect(_on_continue_expired)
	hud.quit_to_title_requested.connect(_on_quit_to_title)
	_apply_theme(map.theme_at(map.spawn.x), true)
	EventBus.level_started.emit(level_id)


func _physics_process(delta: float) -> void:
	if completed:
		return
	if player.global_position.y > map.pixel_size().y + kill_margin and not player.is_dead():
		player.kill()
	_update_theme()
	_update_deadline(delta)


# --- Building ---

func _build_tiles() -> void:
	tiles.clear()
	for y in map.height:
		for x in map.width:
			var cell := Vector2i(x, y)
			var atlas := map.tile_for(cell)
			if atlas != LevelMap.NO_TILE:
				tiles.set_cell(cell, 0, atlas)
			if atlas == LevelMap.TILE_ROOT:
				var glow := ROOTS_GLOW.instantiate() as Node2D
				glow.position = tiles.map_to_local(cell) + Vector2(0, LevelMap.TILE_SIZE * 0.5)
				tiles.add_child(glow)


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
		var cell: Vector2i = entity["cell"]
		# Position before entering the tree: enemies remember their spawn point in _ready.
		node.position = entities.to_local(map.cell_bottom_center(cell))
		if node.has_method(&"configure_from_map"):
			node.configure_from_map(map, cell)
		entities.add_child(node)
		if node is CommitTerminal:
			(node as CommitTerminal).committed.connect(_on_committed)
		elif node is LevelExit:
			(node as LevelExit).reached.connect(complete)
		elif node is SiliconIcon:
			icons_total += 1


## @spawner <col> <row> <entity char> <interval> <max alive>
func _build_spawners() -> void:
	for d in map.directives_named("spawner"):
		var scene: PackedScene = entity_scenes.get(d[3])
		if scene == null:
			push_warning("Level %s: spawner for unknown entity '%s'" % [level_id, d[3]])
			continue
		var spawner := EnemySpawner.new()
		spawner.scene = scene
		spawner.interval = float(d[4])
		spawner.max_alive = int(d[5])
		spawner.position = entities.to_local(map.cell_bottom_center(Vector2i(int(d[1]), int(d[2]))))
		entities.add_child(spawner)


## Records available in the level: placed ones plus guaranteed drops
## (enemies, cabinets, icons). Drives the "data migrated %" of the tally.
func count_records() -> int:
	var total := 0
	for node in entities.get_children():
		if node is Pickup and (node as Pickup).kind == &"record":
			total += 1
		elif node is Enemy:
			total += (node as Enemy).data.guaranteed_records()
		elif node.has_method(&"guaranteed_records"):
			total += node.guaranteed_records()
	return total


func _set_camera_limits(camera: Camera2D) -> void:
	var size := map.pixel_size()
	camera.limit_left = 0
	camera.limit_top = 0
	camera.limit_right = int(size.x)
	camera.limit_bottom = int(size.y)
	camera.reset_smoothing()


# --- Themes ---

func _update_theme() -> void:
	var column := int(player.global_position.x / LevelMap.TILE_SIZE)
	var current := map.theme_at(column)
	if current != theme_name:
		_apply_theme(current, false)


func _apply_theme(new_theme: StringName, instant: bool) -> void:
	theme_name = new_theme
	var look: Dictionary = THEME_LOOK.get(new_theme, THEME_LOOK[&"classic"])
	if not completed:
		AudioManager.music(look["music"])
	if _theme_tween:
		_theme_tween.kill()
	var duration := 0.0 if instant else THEME_FADE
	_theme_tween = create_tween().set_parallel(true)
	if ambient:
		_theme_tween.tween_property(ambient, "color", look["ambient"], maxf(duration, 0.01))
	if backdrops:
		for layer in backdrops.get_children():
			var shown: bool = layer.name == look["backdrop"]
			if shown:
				layer.visible = true
			_theme_tween.tween_property(layer, "modulate:a", 1.0 if shown else 0.0, maxf(duration, 0.01))


# --- Deadline ---

func _update_deadline(delta: float) -> void:
	if deadline <= 0.0 or player.is_dead():
		return
	time_left = maxf(time_left - delta, 0.0)
	var shown := ceili(time_left)
	if shown != _last_shown_second:
		_last_shown_second = shown
		EventBus.deadline_changed.emit(shown)
		if shown <= DEADLINE_TICK_FROM and shown > 0:
			AudioManager.sfx(&"deadline_tick")
	if time_left <= 0.0:
		EventBus.banner_requested.emit(tr("BANNER_DEADLINE"))
		player.kill()


func _on_upgrade_bought(id: StringName) -> void:
	if id == &"extension":
		_on_deadline_extended(STORE_EXTENSION)


func _on_deadline_extended(seconds: float) -> void:
	if deadline <= 0.0:
		return
	time_left += seconds
	EventBus.banner_requested.emit(tr("BANNER_EXTENSION") % int(seconds))


# --- Checkpoints and lives ---

func _on_committed(terminal: CommitTerminal) -> void:
	spawn_point = terminal.global_position


func _on_player_died() -> void:
	if GameManager.lose_life():
		hud.show_continue()
		return
	_respawn()


func _respawn() -> void:
	player.respawn(spawn_point)
	time_left = deadline
	if spawn_point != map.cell_bottom_center(map.spawn):
		EventBus.banner_requested.emit(tr("BANNER_ROLLBACK"))
		AudioManager.sfx(&"rollback")


func _on_continue_chosen() -> void:
	GameManager.continue_game()
	_respawn()


func _on_continue_expired() -> void:
	EventBus.banner_requested.emit(tr("GAME_OVER"))
	AudioManager.music(&"")
	AudioManager.sfx(&"game_over")
	if not end_of_level_side_effects:
		return
	await get_tree().create_timer(GAME_OVER_SECONDS).timeout
	SceneLoader.change_scene(Scenes.after_run())


func _on_quit_to_title() -> void:
	if end_of_level_side_effects:
		AudioManager.music(&"")
		SceneLoader.change_scene(Scenes.TITLE)


# --- End of level ---

## Stops the action, adds the bonuses and shows the tally.
func complete() -> void:
	if completed:
		return
	completed = true
	player.use_device_input = false
	player.input = PlayerInput.new()
	player.hurtbox.set_deferred(&"monitoring", false)
	entities.process_mode = Node.PROCESS_MODE_DISABLED
	projectiles.process_mode = Node.PROCESS_MODE_DISABLED
	var result := {
		"time_left": int(time_left),
		"time_bonus": int(time_left) * TIME_BONUS,
		"data_percent": GameManager.records_percent(),
		"data_bonus": GameManager.records_percent() * DATA_BONUS,
		"icons": GameManager.icons_freed,
		"icons_total": icons_total,
		"icon_bonus": GameManager.icons_freed * ICON_BONUS,
	}
	GameManager.add_score(result["time_bonus"] + result["data_bonus"] + result["icon_bonus"])
	result["score"] = GameManager.score
	hud.show_tally(result)
	AudioManager.music(&"")
	AudioManager.sfx(&"level_clear")
	EventBus.level_completed.emit(level_id)
	if not end_of_level_side_effects:
		return
	await get_tree().create_timer(TALLY_SECONDS).timeout
	SceneLoader.change_scene(Scenes.after_run())
