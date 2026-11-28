class_name Level
extends Node2D
## Base level: builds tiles, ladders and entities from a LevelMap text file,
## places the player, sets camera limits and runs the level rules: themes
## (ambient light + backdrop), deadline, COMMIT checkpoints / ROLLBACK,
## spawners and the end-of-level tally.

const ROOTS_GLOW := preload("res://src/level/entities/roots_glow.tscn")
const THEME_FADE := 0.6
const BACKDROP_DIR := "res://assets/backgrounds/"
const BORDER_PILLAR := preload("res://assets/backgrounds/border_pillar.png")
const TALLY_SECONDS := 7.0
const GAME_OVER_SECONDS := 3.0
const STORE_EXTENSION := 60.0
const DEADLINE_TICK_FROM := 10
## Seconds of the victory sting before the floor's music comes back (boss beaten).
const VICTORY_STING := 1.8
## Look of each theme: ambient light of the room, backdrop (a PNG in BACKDROP_DIR, laid
## over the theme's own columns), music. The light tints
## the environment only (tiles, backdrops, props): the characters keep their own colours.
const THEME_LOOK := {
	&"classic": {"ambient": Color(1, 1, 1), "backdrop": &"", "music": &"zone_a"},
	&"lobby": {"ambient": Color(0.88, 0.86, 0.84), "backdrop": &"wall_lobby", "music": &"zone_a"},
	&"office": {"ambient": Color(0.86, 0.9, 1.0), "backdrop": &"windows_office", "music": &"zone_a"},
	&"archive": {"ambient": Color(0.9, 0.84, 0.76), "backdrop": &"wall_archive", "music": &"zone_a"},
	&"legacy": {"ambient": Color(0.94, 0.88, 0.82), "backdrop": &"wall_legacy", "music": &"legacy"},
	&"radicle": {"ambient": Color(0.86, 0.86, 0.96), "backdrop": &"wall_radicle", "music": &"radicle"},
	&"datacenter": {"ambient": Color(0.72, 0.82, 0.96), "backdrop": &"wall_radicle", "music": &"radicle"},
	&"sales": {"ambient": Color(0.88, 0.8, 0.7), "backdrop": &"windows_office", "music": &"radicle"},
	&"warehouse": {"ambient": Color(0.9, 0.9, 0.86), "backdrop": &"wall_warehouse", "music": &"zone_a"},
}
## What the elevator does: level 1 shows the tally then the boss choice, the
## hub goes straight to the choice, a partner's floor returns (hub or finale).
enum ExitMode { TALLY_THEN_SELECT, SELECT, RETURN }

## Tally bonuses.
const TIME_BONUS := 10
const DATA_BONUS := 50
const ICON_BONUS := 1000

@export var level_id: StringName = &"level"
@export_file("*.txt") var map_path: String
## Shared map character -> scene table (see src/data/entity_catalog.tres).
@export var catalog: EntityCatalog = preload("res://src/data/entity_catalog.tres")
## Per-level additions or overrides of the catalog (feet on the cell bottom).
@export var entity_scenes: Dictionary = {}
## Falling this far below the map kills the player.
@export var kill_margin: float = 48.0
## Disabled by tests: they must not change scene or write the save file.
@export var end_of_level_side_effects: bool = true
@export var exit_mode: ExitMode = ExitMode.TALLY_THEN_SELECT
@export var tally_title_key: String = "TALLY_TITLE"
## First-steps hints over the client's head (the first level a visitor meets).
@export var tutorial_hints: bool = false
## Seconds the end-of-level tally stays up.
@export var tally_seconds: float = TALLY_SECONDS
## Map as text, instead of `map_path` (COMMESSA phases are built from chunks).
var map_text: String = ""

var map: LevelMap
var spawn_point: Vector2
var theme_name: StringName = &""
## Deadline in seconds (0 = no deadline) and time left.
var deadline: float = 0.0
var time_left: float = 0.0
var completed: bool = false
var icons_total: int = 0
## Boss arena (from @arena <first col> <last col>), if the level has one.
var boss: Boss
var arena_rect: Rect2
var arena_started: bool = false
var boss_select: BossSelect

var _gate_cells: Array[Vector2i] = []

## Lives lost since the last COMMIT (see _apply_mercy).
var deaths_since_commit: int = 0
## Current ambient light of the room (see _set_room_tint).
var room_tint: Color = Color.WHITE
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
	Enemy.said_lines.clear()   # every level tells its jokes once
	map = LevelMap.parse(map_text) if map_text != "" else LevelMap.load_file(map_path)
	# Map files are plain text: they must be listed in the export include_filter.
	assert(map.height > 0, "Level %s: map '%s' is missing or empty" % [level_id, map_path])
	if map.height == 0:
		push_error("Level %s: map '%s' is missing or empty (check export include_filter)" % [level_id, map_path])
		return
	_build_tiles()
	_build_backdrops()
	_build_ladders()
	_spawn_entities()
	_build_spawners()
	_setup_arena()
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
	if tutorial_hints and end_of_level_side_effects and not GameManager.attract_mode:
		TutorialHints.attach(self, player)
	# Kiosk only: on the web (a LinkedIn link) a player who looks away keeps the run.
	if end_of_level_side_effects and GameManager.config.idle_return_seconds > 0.0 and not OS.has_feature("web"):
		var watchdog := IdleWatchdog.new()
		watchdog.limit = GameManager.config.idle_return_seconds
		add_child(watchdog)
	EventBus.level_started.emit(level_id)


func _physics_process(delta: float) -> void:
	if completed:
		return
	if player.global_position.y > map.pixel_size().y + kill_margin and not player.is_dead():
		player.kill()
	_update_theme()
	_update_deadline(delta)
	if boss and not arena_started and player.global_position.x > arena_rect.position.x + 40.0:
		_start_arena()


# --- Building ---

## Lays each theme's backdrop over the theme's own columns, like the tiles: the look
## changes exactly where the map says (a hard cut, as in the coin-ops), not across
## the whole screen when the client walks past the border. The texture repeats in
## world coordinates, so a backdrop split in two spans stays seamless.
func _build_backdrops() -> void:
	if not backdrops:
		return
	for child in backdrops.get_children():
		child.queue_free()
	for span in map.theme_spans():
		var look: Dictionary = THEME_LOOK.get(span["name"], THEME_LOOK[&"classic"])
		if look["backdrop"] == &"":
			continue
		var texture: Texture2D = load(BACKDROP_DIR + String(look["backdrop"]) + ".png")
		var x0: float = span["from"] * LevelMap.TILE_SIZE
		var x1: float = span["to"] * LevelMap.TILE_SIZE
		var strip := Sprite2D.new()
		strip.name = "%s_%d" % [look["backdrop"], span["from"]]
		strip.texture = texture
		strip.centered = false
		strip.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		strip.region_enabled = true
		strip.region_rect = Rect2(x0, 0.0, x1 - x0, texture.get_height())
		strip.position = Vector2(x0, 0.0)
		backdrops.add_child(strip)
	# A pillar on every border between two rooms, so the cut reads as architecture.
	for span in map.theme_spans().slice(1):
		var pillar := Sprite2D.new()
		pillar.name = "border_%d" % span["from"]
		pillar.texture = BORDER_PILLAR
		pillar.centered = false
		pillar.position = Vector2(span["from"] * LevelMap.TILE_SIZE - BORDER_PILLAR.get_width() * 0.5, 0.0)
		backdrops.add_child(pillar)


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
		var scene := scene_for(entity["char"])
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
			(node as LevelExit).reached.connect(_on_exit_reached)
		elif node is SiliconIcon:
			icons_total += 1


## @spawner <col> <row> <entity char> <interval> <max alive>
func _build_spawners() -> void:
	for d in map.directives_named("spawner"):
		var scene := scene_for(d[3])
		if scene == null:
			push_warning("Level %s: spawner for unknown entity '%s'" % [level_id, d[3]])
			continue
		var spawner := EnemySpawner.new()
		spawner.scene = scene
		spawner.interval = float(d[4])
		spawner.max_alive = int(d[5])
		spawner.position = entities.to_local(map.cell_bottom_center(Vector2i(int(d[1]), int(d[2]))))
		entities.add_child(spawner)


func scene_for(character: String) -> PackedScene:
	var scene: PackedScene = entity_scenes.get(character)
	return scene if scene else catalog.scene_for(character)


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


# --- Boss arena ---

func _setup_arena() -> void:
	var found := map.directives_named("arena")
	if found.is_empty():
		return
	for node in entities.get_children():
		if node is Boss:
			boss = node
	if boss == null:
		push_warning("Level %s: @arena without a boss" % level_id)
		return
	var first := int(found[0][1])
	var last := int(found[0][2])
	var floor_row := int(boss.position.y / LevelMap.TILE_SIZE)
	arena_rect = Rect2(first * LevelMap.TILE_SIZE, LevelMap.TILE_SIZE,
			(last - first + 1) * LevelMap.TILE_SIZE, (floor_row - 1) * LevelMap.TILE_SIZE)
	boss.arena = arena_rect
	boss.level = self
	boss.finished.connect(_on_boss_finished)
	for row in range(1, floor_row):
		_gate_cells.append(Vector2i(first, row))
	for node in entities.get_children():
		if node is LevelExit:
			(node as LevelExit).set_enabled(false)


## The client entered the arena: gate closes behind, camera locks, fight starts.
func _start_arena() -> void:
	arena_started = true
	var wall: Vector2i = LevelMap.THEME_TILES.get(map.theme_at(_gate_cells[0].x), LevelMap.THEME_TILES[LevelMap.DEFAULT_THEME])["wall"]
	for cell in _gate_cells:
		tiles.set_cell(cell, 0, wall)
	var camera := player.get_node("Camera") as Camera2D
	camera.limit_left = int(arena_rect.position.x)
	camera.limit_right = int(arena_rect.end.x)
	Juice.shake(0.3)
	boss.activate()


## Losing a life in the arena resets the fight (gate open, boss waiting).
func _reset_arena() -> void:
	arena_started = false
	for cell in _gate_cells:
		tiles.erase_cell(cell)
	_set_camera_limits(player.get_node("Camera") as Camera2D)
	boss.reset_fight()


func _on_boss_finished(defeated: Boss) -> void:
	GameManager.defeat_boss(defeated.boss_id)
	for cell in _gate_cells:
		tiles.erase_cell(cell)
	for node in entities.get_children():
		if node is LevelExit:
			(node as LevelExit).set_enabled(true)
			node.add_child(ExitPointer.new())
	# The partner went quiet for the last line: a victory sting, then the floor's music
	# again, and the way out is shown (banner + arrows).
	AudioManager.sfx(&"level_clear")
	EventBus.banner_requested.emit(tr("BANNER_EXIT_OPEN"))
	create_tween().tween_callback(_resume_music).set_delay(VICTORY_STING)


func _resume_music() -> void:
	if not completed:
		AudioManager.music(THEME_LOOK.get(theme_name, THEME_LOOK[&"classic"])["music"])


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
	_theme_tween.tween_method(_set_room_tint, room_tint, look["ambient"], maxf(duration, 0.01))


## Tints the room: tiles, ladders, sky, backdrops and the props, not the characters
## (a CanvasModulate would grey out their skin in the cold rooms).
func _set_room_tint(color: Color) -> void:
	room_tint = color
	for node: CanvasItem in [tiles, ladders, get_node_or_null(^"Sky"), get_node_or_null(^"CityMid"), backdrops]:
		if node:
			node.modulate = color
	for node in entities.get_children():
		if node is CanvasItem and not node is Enemy:
			(node as CanvasItem).modulate = color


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
	deaths_since_commit = 0


func _on_player_died() -> void:
	deaths_since_commit += 1
	if GameManager.lose_life():
		hud.show_continue()
		return
	_respawn()


func _respawn() -> void:
	if boss and arena_started and not GameManager.is_boss_defeated(boss.boss_id):
		_reset_arena()
	player.respawn(spawn_point)
	time_left = deadline
	_apply_mercy()
	if spawn_point != map.cell_bottom_center(map.spawn):
		EventBus.banner_requested.emit(tr("BANNER_ROLLBACK"))
		AudioManager.sfx(&"rollback")


## Invisible help (GameConfig.mercy_deaths): stuck on the same stretch, the managers
## still around lose a hit point and the partner restarts weakened. No message: the
## good players never notice, the visitors at the stand get through.
func _apply_mercy() -> void:
	var limit := GameManager.config.mercy_deaths
	if limit <= 0 or deaths_since_commit < limit:
		return
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Enemy
		if enemy == null or enemy is Boss or enemy.health.is_dead():
			continue
		enemy.health.set_current(enemy.health.current - 1)
	if boss and not GameManager.is_boss_defeated(boss.boss_id):
		var hp := ceili(boss.health.max_health * (1.0 - GameManager.config.mercy_boss_damage))
		boss.health.set_current(mini(boss.health.current, hp))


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

func _on_exit_reached() -> void:
	if exit_mode == ExitMode.SELECT:
		_stop_action()
		show_boss_select()
	else:
		complete()


func _stop_action() -> void:
	completed = true
	player.use_device_input = false
	player.input = PlayerInput.new()
	player.hurtbox.set_deferred(&"monitoring", false)
	entities.process_mode = Node.PROCESS_MODE_DISABLED
	projectiles.process_mode = Node.PROCESS_MODE_DISABLED


## "SCEGLI IL TUO AVVERSARIO": the two partners side by side, as peers.
func show_boss_select() -> BossSelect:
	boss_select = BossSelect.new()
	add_child(boss_select)
	boss_select.chosen.connect(_on_boss_chosen)
	return boss_select


func _on_boss_chosen(boss_id: StringName) -> void:
	GameManager.bank_records()
	if end_of_level_side_effects:
		SceneLoader.change_scene(Scenes.BRANCHES[boss_id])


func _after_tally() -> void:
	match exit_mode:
		ExitMode.TALLY_THEN_SELECT:
			show_boss_select()
		ExitMode.RETURN:
			GameManager.bank_records()
			if end_of_level_side_effects:
				SceneLoader.change_scene(Scenes.FINALE if GameManager.are_all_bosses_defeated() else Scenes.HUB)


## Stops the action, adds the bonuses and shows the tally.
func complete() -> void:
	if completed:
		return
	_stop_action()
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
	hud.show_tally(result, tr(tally_title_key))
	AudioManager.music(&"")
	AudioManager.sfx(&"level_clear")
	EventBus.level_completed.emit(level_id)
	if not end_of_level_side_effects:
		return
	await get_tree().create_timer(tally_seconds).timeout
	hud.hide_tally()
	_after_tally()
