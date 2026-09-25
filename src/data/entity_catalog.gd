class_name EntityCatalog
extends Resource
## Map character -> scene spawned at that cell. Shared by every level; a level
## can still override or add characters with Level.entity_scenes.

@export var scenes: Dictionary = {}


func scene_for(character: String) -> PackedScene:
	return scenes.get(character)
