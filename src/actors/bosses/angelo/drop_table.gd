extends BossState
## DROP TABLE: the floor under the client collapses into a crater for a while.

const WIDTH_CELLS := 4


func enter(data: Dictionary = {}) -> void:
	super(data)
	var b := boss
	b.play_animation(&"tell")
	b.say("BOSS_ANGELO_DROP")
	var tiles := b.level.tiles
	var floor_row := int(b.floor_y() / LevelMap.TILE_SIZE)
	var px := int(b.player().global_position.x / LevelMap.TILE_SIZE)
	var first := clampi(px - WIDTH_CELLS / 2, int(b.arena.position.x / 16) + 1, int(b.arena.end.x / 16) - WIDTH_CELLS - 1)
	var crater := Crater.new()
	crater.tiles = tiles
	for i in WIDTH_CELLS:
		crater.cells.append(Vector2i(first + i, floor_row))
	b.spawn(crater, Vector2.ZERO)


func physics_update(delta: float) -> void:
	time += delta
	settle(delta)
	if time >= boss.timed(1.2):
		boss.play_animation(&"attack")
	if time >= boss.timed(1.6):
		back_to_idle()
