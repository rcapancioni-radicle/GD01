extends BossState
## Stretta di mano: a dash with the hand out. On contact it hurts and takes budget.

const TELL := 0.45
const DASH := 0.6
const RECOVER := 0.5
const SPEED := 230.0

var _grab: Hitbox


func enter(data: Dictionary = {}) -> void:
	super(data)
	var b := boss
	b.face_player()
	b.play_animation(&"tell")
	b.say("BOSS_ROBERTO_DEAL")
	_grab = b.get_node("%GrabHitbox")
	_grab.deactivate()


func exit() -> void:
	_grab.deactivate()


func physics_update(delta: float) -> void:
	var b := boss
	time += delta
	b.apply_gravity(delta)
	var tell := b.timed(TELL)
	if time >= tell and time < tell + DASH:
		if not _grab.active:
			_grab.activate()
			b.play_animation(&"attack")
			AudioManager.sfx(&"grab")
		b.velocity.x = b.facing * SPEED * b.speed
		# Stop at the arena edge.
		var x := b.global_position.x + b.velocity.x * delta
		if x < b.arena.position.x + 24.0 or x > b.arena.end.x - 24.0:
			b.velocity.x = 0.0
	else:
		_grab.deactivate()
		b.brake(delta, 900.0)
	b.move_and_slide()
	if time >= tell + DASH + RECOVER:
		back_to_idle()
