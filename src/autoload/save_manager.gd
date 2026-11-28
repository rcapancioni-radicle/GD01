extends Node
## Persists high scores, settings and progress as JSON in user://.
## Missing or corrupted files fall back to defaults.

const SAVE_VERSION := 1
const MAX_HIGH_SCORES := 10
const INITIALS_LENGTH := 3
const RENAMED_INITIALS := {"ANG": "DEV", "ROB": "COM"}
const DEFAULT_TOP_SCORE := 50000

var save_path: String = "user://save.json"
var data: Dictionary = {}


func _ready() -> void:
	load_game()
	apply_settings()


func default_data() -> Dictionary:
	# Default table: the two partners tie at the top, as peers.
	var names: Array[String] = ["DEV", "COM", "RAD", "CRM", "ERP", "SQL", "API", "DB ", "APP", "BKP"]
	var scores: Array[int] = [50000, 50000, 40000, 30000, 25000, 20000, 15000, 10000, 7500, 5000]
	var table: Array = []
	for i in names.size():
		table.append({"initials": names[i], "score": scores[i]})
	return {
		"version": SAVE_VERSION,
		"high_scores": table,
		"settings": {
			"music_volume": 0.8,
			"sfx_volume": 1.0,
			"fullscreen": false,
			"locale": "it",
			"touch_controls": "auto",
		},
		"progress": {
			"max_level": 1,
		},
		# COMMESSA mode: best delivery ever and the best of the daily challenge (date YYYYMMDD).
		"commessa": {
			"best": 0,
			"daily_date": 0,
			"daily_best": 0,
		},
		# MIGRAZIONE IN 90 SECONDI: best score.
		"migration": {
			"best": 0,
		},
	}


func load_game() -> void:
	data = default_data()
	if not FileAccess.file_exists(save_path):
		return
	var json := JSON.new()
	if json.parse(FileAccess.get_file_as_string(save_path)) != OK or not json.data is Dictionary:
		push_warning("SaveManager: corrupted save at %s, using defaults" % save_path)
		return
	_merge(data, json.data as Dictionary)
	data["high_scores"] = _sanitize_scores(data["high_scores"])
	# Older saves carried the partners' initials in the default rows: roles only now.
	for entry: Dictionary in data["high_scores"]:
		if int(entry["score"]) == DEFAULT_TOP_SCORE and RENAMED_INITIALS.has(entry["initials"]):
			entry["initials"] = RENAMED_INITIALS[entry["initials"]]


func save_game() -> bool:
	var file := FileAccess.open(save_path, FileAccess.WRITE)
	if file == null:
		push_warning("SaveManager: cannot write %s (%s)" % [save_path, FileAccess.get_open_error()])
		return false
	file.store_string(JSON.stringify(data, "\t"))
	return true


## Deletes the save file and restores defaults.
func reset() -> void:
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(save_path))
	data = default_data()


# --- High scores ---

func get_high_scores() -> Array:
	return data["high_scores"]


func top_score() -> int:
	var table := get_high_scores()
	return 0 if table.is_empty() else int(table[0]["score"])


func is_high_score(score: int) -> bool:
	var table := get_high_scores()
	return score > 0 and (table.size() < MAX_HIGH_SCORES or score > int(table[-1]["score"]))


## Inserts a score. Returns its rank (0-based) or -1 if it didn't qualify.
## Ties go below existing entries (the older score keeps its place).
func add_high_score(initials: String, score: int) -> int:
	if not is_high_score(score):
		return -1
	var table := get_high_scores()
	var rank := table.size()
	for i in table.size():
		if score > int(table[i]["score"]):
			rank = i
			break
	table.insert(rank, {"initials": _format_initials(initials), "score": score})
	if table.size() > MAX_HIGH_SCORES:
		table.resize(MAX_HIGH_SCORES)
	return rank


# --- Settings ---

## Records a delivered commessa. Returns {"best", "daily_best", "new_best", "new_daily"}.
func record_commessa(score: int, daily_date: int = 0) -> Dictionary:
	var c: Dictionary = data["commessa"]
	var result := {"new_best": score > int(c["best"]), "new_daily": false}
	if score > int(c["best"]):
		c["best"] = score
	if daily_date > 0:
		if int(c["daily_date"]) != daily_date:
			c["daily_date"] = daily_date
			c["daily_best"] = 0
		if score > int(c["daily_best"]):
			c["daily_best"] = score
			result["new_daily"] = true
	save_game()
	result["best"] = int(c["best"])
	result["daily_best"] = int(c["daily_best"]) if int(c["daily_date"]) == daily_date else 0
	return result


## Best score of today's challenge (0 if not played today).
## Records a quick migration. Returns {"best", "new_best"}.
func record_migration(score: int) -> Dictionary:
	var m: Dictionary = data["migration"]
	var new_best := score > int(m.get("best", 0))
	if new_best:
		m["best"] = score
		save_game()
	return {"best": int(m["best"]), "new_best": new_best}


func daily_best(daily_date: int) -> int:
	var c: Dictionary = data["commessa"]
	return int(c["daily_best"]) if int(c["daily_date"]) == daily_date else 0


func get_setting(key: String, fallback: Variant = null) -> Variant:
	return data["settings"].get(key, fallback)


func set_setting(key: String, value: Variant) -> void:
	data["settings"][key] = value


func apply_settings() -> void:
	TranslationServer.set_locale(str(get_setting("locale", "it")))
	if not DisplayServer.get_name() == "headless":
		var fullscreen: bool = get_setting("fullscreen", false)
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)


# --- Helpers ---

func _format_initials(initials: String) -> String:
	return initials.to_upper().left(INITIALS_LENGTH).rpad(INITIALS_LENGTH)


## Recursively copies known keys from `source` into `target`, keeping defaults for missing ones.
func _merge(target: Dictionary, source: Dictionary) -> void:
	for key in target.keys():
		if not source.has(key):
			continue
		if target[key] is Dictionary and source[key] is Dictionary:
			_merge(target[key], source[key])
		elif target[key] is int and source[key] is float:
			target[key] = int(source[key])
		elif typeof(target[key]) == typeof(source[key]):
			target[key] = source[key]


## JSON numbers come back as floats: normalize and drop malformed entries.
func _sanitize_scores(raw: Variant) -> Array:
	var clean: Array = []
	if raw is Array:
		for entry in raw:
			if entry is Dictionary and entry.has("initials") and entry.has("score"):
				clean.append({"initials": _format_initials(str(entry["initials"])), "score": int(entry["score"])})
	clean.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return a["score"] > b["score"])
	if clean.size() > MAX_HIGH_SCORES:
		clean.resize(MAX_HIGH_SCORES)
	return clean
