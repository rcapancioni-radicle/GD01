extends GutTest
## Legacy hall steam vents: rest, warning puffs, then a jet that hurts; only the jet hits.

const VENT := preload("res://src/level/props/steam_vent.tscn")


func _vent() -> SteamVent:
	var vent: SteamVent = VENT.instantiate()
	add_child_autofree(vent)
	return vent


func _advance(vent: SteamVent, seconds: float) -> void:
	for i in int(round(seconds * 60.0)):
		vent._physics_process(1.0 / 60.0)


func test_cycle_rest_warn_blow() -> void:
	var vent := _vent()
	assert_eq(vent.phase, SteamVent.Phase.REST)
	assert_false(vent.active, "harmless at rest")
	_advance(vent, vent.rest_time + 0.05)
	assert_eq(vent.phase, SteamVent.Phase.WARN, "a warning puff first")
	assert_false(vent.active)
	_advance(vent, vent.warn_time)
	assert_eq(vent.phase, SteamVent.Phase.BLOW)
	assert_true(vent.active, "the jet hurts")
	assert_false(vent.parryable, "a fixed hazard can't be parried")
	_advance(vent, vent.blow_time)
	assert_eq(vent.phase, SteamVent.Phase.REST)
	assert_false(vent.active)


func test_neighbours_run_out_of_phase() -> void:
	var a: SteamVent = VENT.instantiate()
	var b: SteamVent = VENT.instantiate()
	a.configure_from_map(null, Vector2i(10, 12))
	b.configure_from_map(null, Vector2i(11, 12))
	assert_ne(a._time, b._time)
	a.free()
	b.free()
