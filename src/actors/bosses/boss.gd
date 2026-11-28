class_name Boss
extends Enemy
## A partner (Angelo or Roberto) as an arcade boss. Peers by design: same HP,
## same phase threshold, same speed bonus when fought second
## (GameManager.boss_speed_multiplier). No stagger: hits only flash.
## States: Wait -> Intro -> Idle <-> attacks -> Defeated.

signal phase_changed(phase: int)
signal finished(boss: Boss)

@export var boss_id: StringName = &"angelo"
## Translation keys.
@export var title_key: String = ""
@export var intro_key: String = ""
@export var defeat_key: String = ""
@export var stamp_key: String = ""
@export var taunt_keys: Array[String] = []
## Attack states available in each phase (picked in turn, never twice in a row).
@export var phase1_attacks: Array[StringName] = []
@export var phase2_attacks: Array[StringName] = []
@export_range(0.0, 1.0) var phase2_threshold: float = 0.5
## Seconds between attacks (divided by the speed multiplier).
@export var idle_time: float = 1.1

var phase: int = 1
var speed: float = 1.0
## World rectangle of the arena (set by Level).
var arena: Rect2
var level: Level
var active: bool = false

var _last_attack: StringName = &""
## Nodes scheduled by spawn_later() and not in the tree yet.
var _pending: Array[Node2D] = []


## Short i-frames after each hit: button mashing can't melt a partner.
const HIT_IFRAMES := 0.35


func _ready() -> void:
	super()
	add_to_group(&"bosses")
	health.invulnerability_time = HIT_IFRAMES
	speed = GameManager.boss_speed_multiplier(boss_id)
	health.health_changed.connect(func(current: int, maximum: int) -> void:
		EventBus.boss_health_changed.emit(current, maximum))


## Starts the fight (the client entered the arena).
func activate() -> void:
	if active:
		return
	active = true
	EventBus.boss_started.emit(tr(title_key), health.max_health)
	EventBus.boss_health_changed.emit(health.current, health.max_health)  # maybe weakened (mercy)
	state_machine.transition_to(&"Intro")


## Seconds scaled by the speed multiplier (the second boss is quicker).
func timed(seconds: float) -> float:
	return seconds / speed


func health_ratio() -> float:
	return float(health.current) / health.max_health


## Next attack state: rotates through the phase's list, avoiding repeats.
func next_attack() -> StringName:
	var pool := phase2_attacks if phase == 2 else phase1_attacks
	if pool.is_empty():
		return &"Idle"
	var choices := pool.filter(func(a: StringName) -> bool: return a != _last_attack)
	if choices.is_empty():
		choices = pool
	_last_attack = choices[rng.randi() % choices.size()]
	return _last_attack


func taunt() -> void:
	if not taunt_keys.is_empty():
		say(taunt_keys[rng.randi() % taunt_keys.size()])


## Arena helpers.
func floor_y() -> float:
	return arena.end.y


func arena_center_x() -> float:
	return arena.get_center().x


## Spawns something in the level (projectiles, hazards) at a world position.
## Tagged "boss_fx" so a reset can clear it.
func spawn(node: Node2D, at: Vector2) -> Node2D:
	node.position = at
	node.add_to_group(&"boss_fx")
	get_parent().add_child(node)
	return node


## Spawns `node` after `delay` seconds (game time). The timer is connected to a
## method of the boss, so it is dropped automatically if the boss goes away.
func spawn_later(node: Node2D, at: Vector2, delay: float) -> void:
	_pending.append(node)
	get_tree().create_timer(delay, false).timeout.connect(_spawn_pending.bind(node, at))


func _spawn_pending(node: Node2D, at: Vector2) -> void:
	if node in _pending:
		_pending.erase(node)
		spawn(node, at)


func _exit_tree() -> void:
	_free_pending()


func _free_pending() -> void:
	for node in _pending:
		node.free()
	_pending.clear()


## The client lost a life during the fight: back to the start, full health.
func reset_fight() -> void:
	_free_pending()
	for node in get_tree().get_nodes_in_group(&"boss_fx"):
		node.queue_free()
	active = false
	phase = 1
	_last_attack = &""
	health.invulnerable = false
	health.reset()
	global_position = spawn_position
	velocity = Vector2.ZERO
	modulate.a = 1.0
	state_machine.transition_to(&"Wait")


func _on_hurt(hitbox: Hitbox, damage_taken: int) -> void:
	if damage_taken <= 0:
		return
	flash.flash()
	GameManager.register_hit()
	AudioManager.sfx(&"hit", 0.1)
	Fx.paper_burst(self, hitbox.global_position, 4)
	Juice.hit_stop(hitbox.hit_stop)
	if phase == 1 and health_ratio() <= phase2_threshold and not health.is_dead():
		phase = 2
		Juice.shake(0.5)
		taunt()
		phase_changed.emit(phase)


func _on_died() -> void:
	state_machine.transition_to(&"Defeated")


## Bosses are not "out of the meeting": the Defeated state handles the ending.
func finish_defeat() -> void:
	var gained := GameManager.add_combo_score(data.score)
	Fx.score_popup(self, global_position + Vector2(0, -sprite_height() - 8), "%d" % gained)
	finished.emit(self)
