extends BossState
## Generic rain: `count` projectiles fall from the arena ceiling at random x.
## Used for node_modules and the invoices. Configure it in the boss scene.

@export var look: String = "invoice"
@export var count: int = 8
@export var interval: float = 0.22
@export var start_delay: float = 0.3
@export var fall_gravity: float = 260.0
## Random horizontal drift (px/s).
@export var drift: float = 20.0
@export var recover: float = 1.2
@export var bubble_key: String = ""
## Pose while the rain comes down (arms up).
@export var animation: StringName = &"cast"


func enter(_data: Dictionary = {}) -> void:
	var b := boss
	b.play_animation(animation)
	b.say(bubble_key)
	for i in count:
		var p := BossProjectile.make(look)
		p.fall_gravity = fall_gravity
		p.velocity = Vector2(b.rng.randf_range(-drift, drift), 25.0)
		var x := b.arena.position.x + 24.0 + b.rng.randf() * (b.arena.size.x - 48.0)
		b.spawn_later(p, Vector2(x, b.arena.position.y + 20.0), b.timed(interval * i + start_delay))


func physics_update(delta: float) -> void:
	settle(delta)
	if elapsed >= boss.timed(interval * count + recover):
		back_to_idle()
