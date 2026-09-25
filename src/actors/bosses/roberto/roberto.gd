extends Boss
## Roberto, the salesman: lives to invoice. Untouchable while his contract
## clauses stand or while he is away ("ti chiamo io"); Lunch handles its own.

var _hidden: bool = false


func set_hidden(hidden: bool) -> void:
	_hidden = hidden


## Never raises new clauses while old ones still stand.
func next_attack() -> StringName:
	var attack := super()
	if attack == &"Clauses" and not get_tree().get_nodes_in_group(&"clauses").is_empty():
		attack = &"Quotes"
	return attack


func reset_fight() -> void:
	_hidden = false
	super()


func _physics_process(_delta: float) -> void:
	var shielded := not get_tree().get_nodes_in_group(&"clauses").is_empty()
	if state_machine.current_state_name() != &"Lunch":
		health.invulnerable = shielded or _hidden
	sprite.self_modulate = Color(1, 1, 1, 0.55) if shielded else Color.WHITE
