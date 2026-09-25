class_name Hitbox
extends Area2D
## Deals damage to Hurtboxes that overlap it while active.
## Each target is hit at most once per activation (see activate()).

## Emitted after a Hurtbox accepted this hit.
signal hit_landed(hurtbox: Area2D)

@export var damage: int = 1
## Knockback strength applied to the target (direction is decided by the target).
@export var knockback: float = 1.0
## Persistent hazards hit the same target again (its i-frames still apply).
@export var repeat_hits: bool = false
## Game feel: global freeze when this hit lands (seconds).
@export var hit_stop: float = 0.0
## Optional status effect: target speed multiplier for `slow_time` seconds.
@export var slow_factor: float = 1.0
@export var slow_time: float = 0.0
## Optional: budget taken from the client on hit (Roberto's handshake).
@export var steal_budget: int = 0
## What kind of attack this is (&"melee", &"charged", &"card", &"select"...):
## enemies take extra damage from their weakness (EnemyData.weakness).
@export var kind: StringName = &""
## The client can parry it ("obiezione gestita"). Fixed hazards are not parryable.
@export var parryable: bool = true
@export var active: bool = true:
	set(value):
		if value and not active:
			_hit_targets.clear()
		active = value

var _hit_targets: Array[Area2D] = []


func _init() -> void:
	# Hitboxes are detected by Hurtboxes: they don't need to monitor.
	monitoring = false
	monitorable = true


## Re-arms the hitbox so previous targets can be hit again.
func activate() -> void:
	_hit_targets.clear()
	active = true


func deactivate() -> void:
	active = false


func can_hit(hurtbox: Area2D) -> bool:
	return active and (repeat_hits or hurtbox not in _hit_targets)


func register_hit(hurtbox: Area2D) -> void:
	_hit_targets.append(hurtbox)
	hit_landed.emit(hurtbox)
