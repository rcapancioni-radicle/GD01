extends GutTest
## Static checks on the game code for patterns that crash release builds.

const SOURCE_DIR := "res://src"


func _scripts(dir_path: String, out: Array[String]) -> Array[String]:
	var dir := DirAccess.open(dir_path)
	for sub in dir.get_directories():
		_scripts(dir_path.path_join(sub), out)
	for file in dir.get_files():
		if file.ends_with(".gd"):
			out.append(dir_path.path_join(file))
	return out


## A lambda connected to a SceneTree timer outlives the node that created it:
## when it fires after a scene change it calls into freed objects, which crashes
## exported (release) builds. Use a bound method (obj.method.bind(...)) instead.
func test_no_lambdas_on_scene_tree_timers() -> void:
	var offenders: Array[String] = []
	for path in _scripts(SOURCE_DIR, []):
		var lines := FileAccess.get_file_as_string(path).split("\n")
		for i in lines.size():
			var line := lines[i]
			var next := lines[i + 1] if i + 1 < lines.size() else ""
			if "create_timer(" in line and ".connect(" in line and ("func(" in line or "func(" in next):
				offenders.append("%s:%d" % [path, i + 1])
	assert_eq(offenders, [] as Array[String], "lambdas on SceneTree timers")


## Lambdas connected to autoload signals (EventBus...) are not tied to the node
## that created them: connect a method instead.
func test_no_lambdas_on_autoload_signals() -> void:
	var offenders: Array[String] = []
	for path in _scripts(SOURCE_DIR, []):
		if path.contains("/autoload/"):
			continue
		var lines := FileAccess.get_file_as_string(path).split("\n")
		for i in lines.size():
			var line := lines[i]
			for autoload in ["EventBus.", "GameManager.", "SaveManager.", "AudioManager.", "SceneLoader.", "Juice."]:
				if line.contains(autoload) and ".connect(func" in line:
					offenders.append("%s:%d" % [path, i + 1])
	assert_eq(offenders, [] as Array[String], "lambdas on autoload signals")
