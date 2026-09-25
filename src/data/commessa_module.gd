class_name CommessaModule
extends Resource
## A Radicle module offered between the phases of a commessa. Picking it adds
## `id` to the run upgrades (GameManager.upgrades), like the Store does.

@export var id: StringName = &""
@export var name_key: String = ""
@export var desc_key: String = ""
## How many times it can be picked in one commessa (0 = no limit).
@export var max_picks: int = 1
