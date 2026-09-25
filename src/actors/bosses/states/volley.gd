extends BossState
## Generic volley: fires `shots` in turn (count per phase, fixed interval).
## Used for API REST, Preventivi, Upselling. Configure it in the boss scene.

@export var shots: Array[BossShot] = []
@export var count_phase1: int = 3
@export var count_phase2: int = 5
@export var interval: float = 0.25
@export var start_delay: float = 0.35
@export var recover: float = 0.5
@export var bubble_key: String = ""
@export var tell_animation: StringName = &"tell"

var _count: int = 0
var _fired: int = 0


func enter(_data: Dictionary = {}) -> void:
	var b := boss
	_fired = 0
	_count = count_phase2 if b.phase == 2 else count_phase1
	b.face_player()
	b.play_animation(tell_animation)
	b.say(bubble_key)


func physics_update(delta: float) -> void:
	var b := boss
	settle(delta)
	b.face_player()
	# Every shot that is due this frame (several at once when interval is 0).
	while _fired < _count and elapsed >= b.timed(start_delay + _fired * interval):
		_fire(shots[_fired % shots.size()])
		_fired += 1
		b.play_animation(&"attack")
	if _fired >= _count and elapsed >= b.timed(start_delay + _count * interval + recover):
		back_to_idle()


func _fire(shot: BossShot) -> void:
	var b := boss
	var p := BossProjectile.make(shot.look, shot.token_color)
	var vx := shot.velocity.x
	if shot.aim_at_player:
		vx = clampf(absf(b.vector_to_player().x), 60.0, 220.0) * 0.9
	p.velocity = Vector2(b.facing * vx * b.speed, shot.velocity.y)
	p.fall_gravity = shot.fall_gravity
	p.return_after = shot.return_after
	p.breaks_on_world = shot.breaks_on_world
	p.homing_turn = shot.homing_turn
	p.lifetime = shot.lifetime
	b.spawn(p, b.global_position + Vector2(b.facing * shot.offset.x, shot.offset.y))
	AudioManager.sfx(shot.sfx, 0.1)
