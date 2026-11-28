class_name HealthComponent
extends Node
## Hit points with optional post-hit invulnerability (i-frames).

signal health_changed(current: int, maximum: int)
signal damaged(amount: int)
signal healed(amount: int)
signal died

@export var max_health: int = 5
## Seconds of invulnerability after taking damage (0 = none).
@export var invulnerability_time: float = 0.0
## Manual invulnerability (e.g. scripted phases), independent from i-frames.
@export var invulnerable: bool = false

var current: int
var _invulnerable_left: float = 0.0


func _ready() -> void:
	current = max_health


func _physics_process(delta: float) -> void:
	tick(delta)


## Advances the i-frame timer (called every physics frame; exposed for tests).
func tick(delta: float) -> void:
	_invulnerable_left = maxf(_invulnerable_left - delta, 0.0)


func is_dead() -> bool:
	return current <= 0


func has_iframes() -> bool:
	return _invulnerable_left > 0.0


func can_take_damage() -> bool:
	return not is_dead() and not invulnerable and not has_iframes()


## Applies damage and returns the amount actually taken.
func damage(amount: int) -> int:
	if amount <= 0 or not can_take_damage():
		return 0
	var taken := mini(amount, current)
	current -= taken
	_invulnerable_left = invulnerability_time
	damaged.emit(taken)
	health_changed.emit(current, max_health)
	if current == 0:
		died.emit()
	return taken


## Instant death regardless of i-frames (e.g. falling off the level).
func kill() -> void:
	if is_dead():
		return
	var taken := current
	current = 0
	damaged.emit(taken)
	health_changed.emit(current, max_health)
	died.emit()


func heal(amount: int) -> int:
	if amount <= 0 or is_dead():
		return 0
	var restored := mini(amount, max_health - current)
	if restored > 0:
		current += restored
		healed.emit(restored)
		health_changed.emit(current, max_health)
	return restored


func reset() -> void:
	current = max_health
	_invulnerable_left = 0.0
	health_changed.emit(current, max_health)


## Sets the hit points directly (clamped to 1..max, not a hit: no i-frames, no death).
func set_current(value: int) -> void:
	current = clampi(value, 1, max_health)
	health_changed.emit(current, max_health)


## Starts i-frames without damage (e.g. after respawn).
func grant_iframes(seconds: float) -> void:
	_invulnerable_left = maxf(_invulnerable_left, seconds)
