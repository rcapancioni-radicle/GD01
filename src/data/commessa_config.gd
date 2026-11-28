class_name CommessaConfig
extends Resource
## The COMMESSA mode: a client project in three phases built from room chunks
## (src/data/commessa/chunks/*.txt), a module to pick between phases, the
## project triangle and the daily challenge. Edit commessa_config.tres.

const CHUNK_DIR := "res://src/data/commessa/chunks/"
const PATH := "res://src/data/commessa/commessa_config.tres"


## The game's COMMESSA configuration (loaded on demand: no preload cycles with the level).
static func default() -> CommessaConfig:
	return load(PATH) as CommessaConfig

@export var sectors: Array[CommessaSector] = []
## Kinds of project, one picked by the seed (each with its own goal).
@export var projects: Array[CommessaProject] = []
@export var triangles: Array[CommessaTriangle] = []
@export var modules: Array[CommessaModule] = []
## Chunk ids (file names without .txt).
@export var start_chunks: Array[String] = ["start_lobby"]
@export var middle_chunks: Array[String] = []
@export var end_chunks: Array[String] = ["end_store"]
## Go-live arena per partner (the partner is picked by the seed).
@export var arena_chunks: Dictionary[StringName, String] = {&"angelo": "arena_angelo", &"roberto": "arena_roberto"}
## Middle chunks in each phase (the last phase ends in the arena instead of the Store).
@export var middle_per_phase: Array[int] = [3, 4, 4]
@export var seconds_per_chunk: float = 35.0
## Modules offered between two phases.
@export var offers: int = 3
## Deadline added by each "cloud" module.
@export var cloud_seconds: float = 30.0


func chunk_path(id: String) -> String:
	return CHUNK_DIR + id + ".txt"


func triangle(id: StringName) -> CommessaTriangle:
	for t in triangles:
		if t.id == id:
			return t
	return triangles[0] if not triangles.is_empty() else null


func module(id: StringName) -> CommessaModule:
	for m in modules:
		if m.id == id:
			return m
	return null
