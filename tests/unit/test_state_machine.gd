extends GutTest
## StateMachine / State contract.


class CountingState extends State:
	var enters: int = 0
	var exits: int = 0
	var last_data: Dictionary = {}

	func enter(data: Dictionary = {}) -> void:
		enters += 1
		last_data = data

	func exit() -> void:
		exits += 1


var actor: Node
var machine: StateMachine
var idle: CountingState
var run: CountingState


func _build(initial: StringName = &"") -> void:
	actor = Node.new()
	machine = StateMachine.new()
	idle = CountingState.new()
	idle.name = "Idle"
	run = CountingState.new()
	run.name = "Run"
	machine.add_child(idle)
	machine.add_child(run)
	if initial == &"Run":
		machine.initial_state = run
	actor.add_child(machine)
	add_child_autofree(actor)


func test_starts_in_first_state_and_injects_actor() -> void:
	_build()
	assert_eq(machine.current_state_name(), &"Idle")
	assert_eq(idle.enters, 1)
	assert_eq(idle.actor, actor)
	assert_eq(idle.state_machine, machine)


func test_exported_initial_state_wins() -> void:
	_build(&"Run")
	assert_eq(machine.current_state_name(), &"Run")
	assert_eq(idle.enters, 0)


func test_transition_calls_exit_then_enter_with_data() -> void:
	_build()
	machine.transition_to(&"Run", {"speed": 2})
	assert_eq(idle.exits, 1)
	assert_eq(run.enters, 1)
	assert_eq(run.last_data, {"speed": 2})


func test_emits_state_changed() -> void:
	_build()
	watch_signals(machine)
	machine.transition_to(&"Run")
	assert_signal_emitted_with_parameters(machine, "state_changed", [&"Idle", &"Run"])


func test_only_the_active_state_can_request_transitions() -> void:
	_build()
	run.finish(&"Idle")
	assert_eq(machine.current_state_name(), &"Idle", "inactive state is ignored")
	assert_eq(idle.enters, 1)
	idle.finish(&"Run")
	assert_eq(machine.current_state_name(), &"Run")


func test_unknown_state_is_ignored() -> void:
	_build()
	machine.transition_to(&"Nope")
	assert_eq(machine.current_state_name(), &"Idle")
	assert_eq(idle.exits, 0)
