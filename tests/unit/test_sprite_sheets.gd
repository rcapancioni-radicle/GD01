extends GutTest
## The sprite manifest is the replacement contract for final art: every entry
## must point to a sheet whose size matches the declared frame layout.


func test_manifest_lists_core_characters() -> void:
	for id in [&"client", &"angelo", &"roberto", &"micromanager", &"manager_in_call", &"excel_keeper"]:
		assert_true(SpriteSheets.has_sheet(id), "missing sheet %s" % id)


func test_every_sheet_matches_its_frame_layout() -> void:
	var manifest := SpriteSheets.manifest()
	for id: String in manifest:
		var entry: Dictionary = manifest[id]
		var texture := load(entry["path"]) as Texture2D
		assert_not_null(texture, "%s: texture not found" % id)
		if texture == null:
			continue
		var size := SpriteSheets.frame_size(id)
		assert_eq(texture.get_width() % size.x, 0, "%s: width not a multiple of frame width" % id)
		assert_eq(texture.get_height() % size.y, 0, "%s: height not a multiple of frame height" % id)
		var frame_count := (texture.get_width() / size.x) * (texture.get_height() / size.y)
		for anim: String in entry["animations"]:
			for index in entry["animations"][anim]["frames"]:
				assert_lt(int(index), frame_count, "%s/%s: frame %d out of range" % [id, anim, int(index)])


func test_bosses_share_the_same_layout() -> void:
	# Peers: same frame size and the same animation set.
	var manifest := SpriteSheets.manifest()
	assert_eq(SpriteSheets.frame_size(&"angelo"), SpriteSheets.frame_size(&"roberto"))
	assert_eq(manifest["angelo"]["animations"].keys(), manifest["roberto"]["animations"].keys())


func test_built_frames_use_atlas_regions() -> void:
	var frames := SpriteSheets.get_frames(&"client")
	assert_true(frames.has_animation(&"walk"))
	assert_eq(frames.get_frame_count(&"walk"), 4)
	var first := frames.get_frame_texture(&"walk", 0) as AtlasTexture
	assert_eq(first.region, Rect2(64, 0, 32, 48))
	assert_false(frames.get_animation_loop(&"attack"))


func test_qr_code_to_the_website_is_present() -> void:
	var qr := load("res://assets/brand/qr_radicle.png") as Texture2D
	assert_not_null(qr)
	assert_eq(qr.get_width(), qr.get_height(), "square")
