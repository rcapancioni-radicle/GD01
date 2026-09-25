class_name CommessaTriangle
extends Resource
## One corner of the project triangle ("time, budget, quality: pick two"): the
## player picks the two they want and pays with the third.

@export var id: StringName = &""
## The two corners kept, and the one sacrificed (localization keys).
@export var name_key: String = ""
@export var cost_key: String = ""
@export var score_multiplier: float = 1.0
## Quality sacrificed: managers have more energy ("more bugs").
@export var enemy_health_bonus: int = 0
## Budget sacrificed: less budget from pickups.
@export var budget_multiplier: float = 1.0
## Time sacrificed: a shorter deadline.
@export var deadline_multiplier: float = 1.0
