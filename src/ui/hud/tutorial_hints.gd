class_name TutorialHints
extends Node2D
## The first half minute, taught in place (play-tested: "one doesn't know what to do"):
## a short word over the client's head, one at a time, gone as soon as it is done.
## AVANTI (if the player stands still) -> SALTA -> COLPISCI (when a manager is near)
## -> SCATTA. With the keyboard or a pad the word carries the key; on a phone the
## matching on-screen button pulses instead.

enum Step { MOVE, JUMP, ATTACK, DASH, DONE }

const MOVE_AFTER := 2.5
const ATTACK_RANGE := 150.0
const DASH_SECONDS := 6.0
const ABOVE := Vector2(0, -62)
const KEYS := {
	&"move_right": ["->", "->"], &"jump": ["Z", "A"], &"attack": ["X", "X"], &"dash": ["SHIFT", "B"],
}
const WORDS := {Step.MOVE: "HINT_MOVE", Step.JUMP: "HINT_JUMP", Step.ATTACK: "HINT_ATTACK", Step.DASH: "HINT_DASH"}
const ACTIONS := {Step.MOVE: &"move_right", Step.JUMP: &"jump", Step.ATTACK: &"attack", Step.DASH: &"dash"}

var player: Player
var step: Step = Step.MOVE
var _time: float = 0.0
var _start_x: float = 0.0
var _label: Label


static func attach(level: Node, who: Player) -> TutorialHints:
	var hints := TutorialHints.new()
	hints.player = who
	level.add_child(hints)
	return hints


func _ready() -> void:
	z_index = 5
	_start_x = player.global_position.x
	_label = UiKit.outline(UiKit.label(self, "", Vector2.ZERO, Palette.GOLD, 8, false))
	_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_label.size = Vector2(120, 8)
	_label.visible = false


func _physics_process(delta: float) -> void:
	_time += delta
	var state := player.state_machine.current_state_name()
	match step:
		Step.MOVE:
			if player.global_position.x > _start_x + 40.0:
				_next(Step.JUMP)
		Step.JUMP:
			if state == &"Air" and player.velocity.y < 0.0:
				_next(Step.ATTACK)
		Step.ATTACK:
			if state in [&"Attack", &"Charge"]:
				_next(Step.DASH)
		Step.DASH:
			if state == &"Dash" or _time > DASH_SECONDS:
				_next(Step.DONE)
		Step.DONE:
			queue_free()
	_show(_wanted())
	global_position = player.global_position + ABOVE


## The hint to show now (empty: none yet).
func current() -> String:
	return _label.text if _label.visible else ""


func _wanted() -> String:
	if step == Step.MOVE and _time < MOVE_AFTER:
		return ""
	if step == Step.ATTACK and not _manager_near():
		return ""
	if step == Step.DONE:
		return ""
	var word := tr(WORDS[step])
	if GameManager.touch_mode:
		return word
	var keys: Array = KEYS[ACTIONS[step]]
	return "%s  %s" % [word, keys[1] if not Input.get_connected_joypads().is_empty() else keys[0]]


func _show(text: String) -> void:
	_label.text = text
	_label.visible = text != "" and fmod(_time, 0.9) < 0.7
	_label.position = Vector2(-_label.size.x * 0.5, 0)
	_touch_pulse(ACTIONS.get(step, &"") if text != "" else &"")


func _next(next: Step) -> void:
	step = next
	_time = 0.0


func _manager_near() -> bool:
	for node in get_tree().get_nodes_in_group(&"enemies"):
		var enemy := node as Node2D
		if enemy and enemy.global_position.distance_to(player.global_position) < ATTACK_RANGE:
			return true
	return false


func _touch_pulse(action: StringName) -> void:
	for node in get_tree().get_nodes_in_group(&"touch_controls"):
		(node as TouchControls).set_hint(action)


func _exit_tree() -> void:
	_touch_pulse(&"")
