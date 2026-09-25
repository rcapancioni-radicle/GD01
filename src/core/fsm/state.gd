class_name State
extends Node
## Base class for a state inside a StateMachine. Override the virtual methods
## and emit `transitioned` (or call finish()) to request a state change.

## Emitted to ask the machine to switch to another state (by node name).
signal transitioned(next_state: StringName, data: Dictionary)

## The node driven by the machine (e.g. the Player), injected by StateMachine.
var actor: Node
## The owning machine, injected by StateMachine.
var state_machine: StateMachine
## Seconds (game time) since this state was entered; kept by StateMachine.
var elapsed: float = 0.0


## Called when the state becomes active. `data` carries optional context.
func enter(_data: Dictionary = {}) -> void:
	pass


## Called right before the state is left.
func exit() -> void:
	pass


func update(_delta: float) -> void:
	pass


func physics_update(_delta: float) -> void:
	pass


func handle_input(_event: InputEvent) -> void:
	pass


## Shortcut for transitioned.emit(...).
func finish(next_state: StringName, data: Dictionary = {}) -> void:
	transitioned.emit(next_state, data)
