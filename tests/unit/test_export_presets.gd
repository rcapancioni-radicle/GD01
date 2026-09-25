extends GutTest
## Export presets must ship the plain files the game reads with FileAccess
## (they are not Godot resources, so "all_resources" alone leaves them out).

const REQUIRED_INCLUDES := ["src/data/levels/*.txt", "src/data/commessa/chunks/*.txt", "assets/sprites/sprites.json"]
const REQUIRED_EXCLUDES := ["addons/gut/*", "tests/*", "tools/*", "docs/*"]


func _presets() -> Array[Dictionary]:
	var config := ConfigFile.new()
	assert_eq(config.load("res://export_presets.cfg"), OK)
	var out: Array[Dictionary] = []
	for section in config.get_sections():
		if section.begins_with("preset.") and not section.ends_with(".options"):
			out.append({
				"name": config.get_value(section, "name"),
				"include": String(config.get_value(section, "include_filter", "")),
				"exclude": String(config.get_value(section, "exclude_filter", "")),
			})
	return out


func test_every_preset_ships_level_maps_and_sprite_manifest() -> void:
	var presets := _presets()
	assert_eq(presets.size(), 4)
	for preset in presets:
		for pattern in REQUIRED_INCLUDES:
			assert_string_contains(preset["include"], pattern, "%s includes %s" % [preset["name"], pattern])


func test_every_preset_excludes_dev_folders() -> void:
	for preset in _presets():
		for pattern in REQUIRED_EXCLUDES:
			assert_string_contains(preset["exclude"], pattern, "%s excludes %s" % [preset["name"], pattern])


func test_all_level_maps_are_covered_by_the_include_pattern() -> void:
	var dir := DirAccess.open("res://src/data/levels")
	for file in dir.get_files():
		if not file.ends_with(".import"):
			assert_true(file.ends_with(".txt"), "%s is matched by src/data/levels/*.txt" % file)
