class_name EnemySpawner
extends Node2D
## Keeps sending managers while the client is nearby ("meeting invites keep
## coming"). Spawned managers never drop records (the level total stays fixed).

@export var scene: PackedScene
@export var interval: float = 8.0
@export var max_alive: int = 1
## Active only while the client is within this horizontal distance...
@export var activation_range: float = 260.0
## ...but not closer than this (no enemies popping on the client's head).
@export var min_distance: float = 64.0

var _timer: float = 0.0
var _alive: Array[Enemy] = []


func _physics_process(delta: float) -> void:
	var player := get_tree().get_first_node_in_group(&"player") as Player
	if player == null or player.is_dead():
		return
	var dx := absf(player.global_position.x - global_position.x)
	if dx > activation_range:
		_timer = 0.0
		return
	_timer += delta
	if _timer >= interval and dx >= min_distance and _alive.size() < max_alive:
		_timer = 0.0
		spawn()


func spawn() -> Enemy:
	var enemy := scene.instantiate() as Enemy
	enemy.suppress_record_drops = true
	enemy.position = position
	get_parent().add_child(enemy)
	_alive.append(enemy)
	enemy.tree_exited.connect(func() -> void: _alive.erase(enemy))
	Fx.paper_burst(self, global_position + Vector2(0, -16), 6)
	return enemy


func alive_count() -> int:
	return _alive.size()
