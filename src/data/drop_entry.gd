class_name DropEntry
extends Resource
## One line of an enemy's drop table.

## Pickup kind: &"budget", &"record" or &"patch" (see Pickup.KINDS).
@export var kind: StringName = &"budget"
## Probability 0..1; 1 means guaranteed (counted in the level's record total).
@export_range(0.0, 1.0) var chance: float = 1.0
@export var count: int = 1


func is_guaranteed() -> bool:
	return chance >= 1.0
