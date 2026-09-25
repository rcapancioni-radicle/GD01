class_name Hurtbox
extends Area2D
## Receives hits from overlapping active Hitboxes and forwards damage to a
## HealthComponent. Polls overlaps every physics frame, so a target standing in
## a hazard is hit again as soon as its i-frames end.

## Emitted when a hit is accepted; `hitbox` tells the source (for knockback).
signal hurt(hitbox: Hitbox, damage_taken: int)
## Emitted when `blocker` stopped a hit (shields).
signal blocked(hitbox: Hitbox)

@export var health: HealthComponent
## Optional shield: func(hitbox) -> bool. Returning true cancels the hit.
var blocker: Callable = Callable()
## Optional: func(hitbox) -> int, the damage actually dealt (weak spots).
var damage_modifier: Callable = Callable()


func _init() -> void:
	monitoring = true
	monitorable = false


func _physics_process(_delta: float) -> void:
	if not monitoring or health == null or not health.can_take_damage():
		return
	for area in get_overlapping_areas():
		var hitbox := area as Hitbox
		if hitbox != null and hitbox.can_hit(self):
			receive(hitbox)
			return


## Applies a hit (also callable directly, e.g. by tests or scripted events).
func receive(hitbox: Hitbox) -> void:
	if blocker.is_valid() and blocker.call(hitbox):
		hitbox.register_hit(self)
		blocked.emit(hitbox)
		return
	var amount := int(damage_modifier.call(hitbox)) if damage_modifier.is_valid() else hitbox.damage
	var taken := health.damage(amount)
	hitbox.register_hit(self)
	hurt.emit(hitbox, taken)
