extends BossState
## Rilascio in produzione: DEPLOY 3..2..1, then shockwaves both ways.

var _count: int = 3
var _fired: bool = false


func enter(data: Dictionary = {}) -> void:
	super(data)
	_count = 3
	_fired = false
	boss.play_animation(&"tell")
	boss.say("BOSS_ANGELO_DEPLOY")


func physics_update(delta: float) -> void:
	var b := boss
	time += delta
	settle(delta)
	var step := b.timed(0.45)
	var shown := 3 - int(time / step)
	if shown != _count and shown >= 1:
		_count = shown
		EventBus.banner_requested.emit("DEPLOY %d" % _count)
		AudioManager.sfx(&"deadline_tick")
	if not _fired and time >= step * 3.0:
		_fired = true
		b.play_animation(&"attack")
		Juice.shake(0.5)
		AudioManager.sfx(&"rollback")
		for direction in [-1, 1]:
			var wave := Shockwave.new()
			wave.direction = direction
			wave.speed = 190.0 * b.speed
			wave.limit = b.arena
			b.spawn(wave, Vector2(b.global_position.x, b.floor_y()))
	if time >= step * 3.0 + 1.2:
		back_to_idle()
