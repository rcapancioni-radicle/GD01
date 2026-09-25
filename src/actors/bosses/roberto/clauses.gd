extends BossState
## Clausole: he puts on his glasses (the tell) and raises two parchment walls.
## While they stand he is untouchable; they fall by themselves after a while.

const TELL := 0.6
const LIFETIME := 5.0

var _raised: bool = false


func enter(data: Dictionary = {}) -> void:
	super(data)
	_raised = false
	boss.play_animation(&"tell")  # glasses on
	boss.say("BOSS_ROBERTO_CLAUSE")


func physics_update(delta: float) -> void:
	var b := boss
	time += delta
	settle(delta)
	if not _raised and time >= b.timed(TELL):
		_raised = true
		AudioManager.sfx(&"cabinet")
		for offset in [-40.0, 40.0]:
			var x := clampf(b.global_position.x + offset, b.arena.position.x + 20.0, b.arena.end.x - 20.0)
			var clause := ClauseBarrier.new()
			b.spawn(clause, Vector2(x, b.floor_y()))
			b.get_tree().create_timer(LIFETIME, false).timeout.connect(
				func() -> void: if is_instance_valid(clause): clause.tear())
	if time >= b.timed(TELL) + 1.0:
		back_to_idle()
