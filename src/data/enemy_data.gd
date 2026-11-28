class_name EnemyData
extends Resource
## Balance and identity of an enemy type. One .tres per enemy in src/data/enemies/.

@export var id: StringName = &"enemy"
## Sheet id in assets/sprites/sprites.json.
@export var sprite_id: StringName = &"micromanager"
@export var max_health: int = 3
@export var score: int = 100
@export var contact_damage: int = 1
@export var move_speed: float = 30.0
@export var chase_speed: float = 55.0
@export var detection_range: float = 140.0
@export var attack_range: float = 24.0
## Multiplies the knockback received (0 = immovable).
@export var knockback_scale: float = 1.0
@export var hurt_time: float = 0.25
@export var flying: bool = false
## Attack kind (Hitbox.kind) that hits this manager's weak spot, "" = none.
## Tied to the Radicle modules: charged swing (ERP), SELECT (DB), cards (CRM).
@export var weakness: StringName = &""
@export var weakness_multiplier: int = 2
## Localization key of the line shown in the speech bubble ("" = none).
@export var bubble_key: String = ""
## Sprite of what it throws (the Excel keepers: spreadsheets; the Legacy keeper: punch cards).
@export var projectile_sprite: StringName = &"excel_sheet"
@export var drops: Array[DropEntry] = []


## Rolls the drop table. Returns the pickup kinds to spawn.
func roll_drops(rng: RandomNumberGenerator) -> Array[StringName]:
	var result: Array[StringName] = []
	for entry in drops:
		if entry.is_guaranteed() or rng.randf() < entry.chance:
			for i in entry.count:
				result.append(entry.kind)
	return result


## Records this enemy always drops (used for the level's "data migrated %").
func guaranteed_records() -> int:
	var total := 0
	for entry in drops:
		if entry.kind == &"record" and entry.is_guaranteed():
			total += entry.count
	return total
