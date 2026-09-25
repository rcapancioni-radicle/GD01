class_name CommessaSector
extends Resource
## A client's sector: the look of the three phases (themes) and its name.

@export var id: StringName = &""
@export var name_key: String = ""
@export var brief_key: String = ""
## Theme of each phase (LevelMap.THEME_TILES / Level.THEME_LOOK), ANALISI, SVILUPPO, GO-LIVE.
@export var phase_themes: Array[StringName] = [&"office", &"archive", &"office"]
