extends BossState
## DELETE: the rack platform closest to the client disappears for a while.
## Falls back to DROP TABLE when the arena has no platforms.


func enter(data: Dictionary = {}) -> void:
	super(data)
	var b := boss
	var cells := _closest_platform()
	if cells.is_empty():
		finish(&"DropTable")
		return
	b.play_animation(&"tell")
	b.say("BOSS_ANGELO_DELETE")
	var crater := Crater.new()
	crater.tiles = b.level.tiles
	crater.cells = cells
	crater.label_text = "DELETE"
	crater.with_sparks = false
	b.spawn(crater, Vector2.ZERO)


func physics_update(delta: float) -> void:
	time += delta
	settle(delta)
	if time >= boss.timed(1.2):
		boss.play_animation(&"attack")
	if time >= boss.timed(1.6):
		back_to_idle()


## Cells of the one-way platform run nearest to the client, inside the arena.
func _closest_platform() -> Array[Vector2i]:
	var b := boss
	var map := b.level.map
	var px := b.player().global_position.x / LevelMap.TILE_SIZE
	var best: Array[Vector2i] = []
	var best_distance := INF
	var first_col := int(b.arena.position.x / LevelMap.TILE_SIZE) + 1
	var last_col := int(b.arena.end.x / LevelMap.TILE_SIZE) - 1
	for row in range(1, int(b.floor_y() / LevelMap.TILE_SIZE)):
		var run: Array[Vector2i] = []
		for col in range(first_col, last_col + 2):
			var is_platform := col <= last_col and map.char_at(Vector2i(col, row)) in ["=", "-"]
			if is_platform:
				run.append(Vector2i(col, row))
			elif not run.is_empty():
				var center := (run[0].x + run[-1].x) * 0.5
				if absf(center - px) < best_distance:
					best_distance = absf(center - px)
					best = run.duplicate()
				run.clear()
	return best
