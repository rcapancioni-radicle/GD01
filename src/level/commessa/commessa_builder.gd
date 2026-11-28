class_name CommessaBuilder
extends RefCounted
## Builds the map text of one commessa phase: a left wall, the start chunk, the
## seeded middle chunks (no repeats), then the Store + elevator, or the partner's
## arena in the last phase, and a right wall. Chunk directives are moved to
## absolute columns; the deadline depends on the length, the triangle and "cloud".

const HEIGHT := 15


static func chunk_ids(run: CommessaRun, config: CommessaConfig) -> Array[String]:
	var generator := run.rng(CommessaRun.SALT_CHUNKS + run.phase)
	var ids: Array[String] = [config.start_chunks[generator.randi_range(0, config.start_chunks.size() - 1)]]
	var pool := config.middle_chunks.duplicate()
	CommessaRun.shuffle(pool, generator)
	var count := config.middle_per_phase[mini(run.phase, config.middle_per_phase.size() - 1)]
	for i in mini(count, pool.size()):
		ids.append(pool[i])
	if run.is_last_phase():
		ids.append(config.arena_chunks[run.boss_id])
	else:
		ids.append(config.end_chunks[generator.randi_range(0, config.end_chunks.size() - 1)])
	return ids


static func build(run: CommessaRun, config: CommessaConfig) -> String:
	var ids := chunk_ids(run, config)
	var rows: Array[String] = []
	for y in HEIGHT:
		rows.append("#")
	var directives: Array[String] = ["name COMMESSA_PHASE_%d" % (run.phase + 1), "theme %s 0" % run.phase_theme()]
	var column := 1
	for id in ids:
		var chunk := LevelMap.load_file(config.chunk_path(id))
		assert(chunk.height == HEIGHT, "chunk %s: %d rows, expected %d" % [id, chunk.height, HEIGHT])
		for y in HEIGHT:
			rows[y] += chunk.rows[y]
		for d in chunk.directives_named("theme"):
			directives.append("theme %s %d" % [d[1], column + int(d[2])])
		if not chunk.directives_named("theme").is_empty():
			# A themed room (the legacy hall) ends where it ends: the phase's look comes back.
			directives.append("theme %s %d" % [run.phase_theme(), column + chunk.width])
		for d in chunk.directives_named("spawner"):
			directives.append("spawner %d %s %s %s %s" % [column + int(d[1]), d[2], d[3], d[4], d[5]])
		for d in chunk.directives_named("arena"):
			directives.append("arena %d %d" % [column + int(d[1]), column + int(d[2])])
		column += chunk.width
	for y in HEIGHT:
		rows[y] += "#"
	directives.append("deadline %d" % deadline(run, config, ids.size()))
	var lines: Array[String] = ["; Commessa %d, phase %d: %s" % [run.seed_value, run.phase + 1, ", ".join(ids)]]
	for d in directives:
		lines.append("@" + d)
	lines.append_array(rows)
	return "\n".join(lines) + "\n"


static func deadline(run: CommessaRun, config: CommessaConfig, chunks: int) -> int:
	var seconds := chunks * config.seconds_per_chunk
	if run.triangle:
		seconds *= run.triangle.deadline_multiplier
	seconds += run.module_count(&"cloud") * config.cloud_seconds
	return int(seconds)
