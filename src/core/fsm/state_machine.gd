class_name StateMachine
extends Node
## Generic finite state machine. Every child State is a state, addressed by
## its node name (e.g. &"Idle"). Only the active state may request transitions.

signal state_changed(from_state: StringName, to_state: StringName)

## First active state; defaults to the first State child.
@export var initial_state: State
## Node driven by the states; defaults to this node's parent.
@export var actor: Node
## When true the owner calls physics_step() itself (deterministic ordering,
## e.g. read input -> run state -> clear input).
@export var manual_physics: bool = false

var current_state: State
var _states: Dictionary[StringName, State] = {}


func _ready() -> void:
	if actor == null:
		actor = get_parent()
	for child in get_children():
		if child is State:
			var state := child as State
			_states[state.name] = state
			state.actor = actor
			state.state_machine = self
			state.transitioned.connect(_on_state_transitioned.bind(state))
	if initial_state == null and not _states.is_empty():
		initial_state = _states.values()[0]
	# Children are ready before their parent: wait so states can use the actor.
	if actor != null and not actor.is_node_ready():
		await actor.ready
	if initial_state != null:
		current_state = initial_state
		current_state.elapsed = 0.0
		current_state.enter()


func has_state(state_name: StringName) -> bool:
	return _states.has(state_name)


func current_state_name() -> StringName:
	return current_state.name if current_state else &""


func transition_to(state_name: StringName, data: Dictionary = {}) -> void:
	if not _states.has(state_name):
		push_warning("StateMachine %s: unknown state '%s'" % [get_path(), state_name])
		return
	var from := current_state_name()
	if current_state:
		current_state.exit()
	current_state = _states[state_name]
	current_state.elapsed = 0.0
	current_state.enter(data)
	state_changed.emit(from, state_name)


func _process(delta: float) -> void:
	if current_state:
		current_state.update(delta)


func _physics_process(delta: float) -> void:
	if not manual_physics:
		physics_step(delta)


func physics_step(delta: float) -> void:
	if current_state:
		current_state.elapsed += delta
		current_state.physics_update(delta)


func _unhandled_input(event: InputEvent) -> void:
	if current_state:
		current_state.handle_input(event)


func _on_state_transitioned(next_state: StringName, data: Dictionary, sender: State) -> void:
	if sender != current_state:
		return
	transition_to(next_state, data)
