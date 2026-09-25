class_name SpriteSheets
extends RefCounted
## Builds SpriteFrames from res://assets/sprites/sprites.json, the "replacement
## contract": final art only has to replace the PNGs, keeping frame size and layout.
##
## JSON shape:
## { "client": { "path": "res://...png", "frame_size": [32, 48],
##               "animations": { "idle": { "frames": [0, 1], "fps": 2, "loop": true } } } }

const MANIFEST_PATH := "res://assets/sprites/sprites.json"

static var _manifest: Dictionary = {}
static var _cache: Dictionary[StringName, SpriteFrames] = {}


static func manifest() -> Dictionary:
	if _manifest.is_empty():
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST_PATH))
		if parsed is Dictionary:
			_manifest = parsed
		else:
			push_error("SpriteSheets: invalid manifest %s" % MANIFEST_PATH)
	return _manifest


## Releases the cached textures (called on exit, see GameManager).
static func clear_cache() -> void:
	_cache.clear()
	_manifest = {}


static func has_sheet(id: StringName) -> bool:
	return manifest().has(String(id))


static func frame_size(id: StringName) -> Vector2i:
	var size: Array = manifest()[String(id)]["frame_size"]
	return Vector2i(int(size[0]), int(size[1]))


## Returns cached SpriteFrames for a sheet id, or null if the id is unknown.
static func get_frames(id: StringName) -> SpriteFrames:
	if _cache.has(id):
		return _cache[id]
	if not has_sheet(id):
		push_error("SpriteSheets: unknown sheet '%s'" % id)
		return null
	var frames := build(manifest()[String(id)])
	_cache[id] = frames
	return frames


## A playing AnimatedSprite2D for a sheet, positioned at `at`.
static func make(id: StringName, animation: StringName = &"idle", at: Vector2 = Vector2.ZERO) -> AnimatedSprite2D:
	var sprite := AnimatedSprite2D.new()
	sprite.sprite_frames = get_frames(id)
	sprite.play(animation)
	sprite.position = at
	return sprite


## Builds SpriteFrames from one manifest entry (exposed for tests).
static func build(entry: Dictionary) -> SpriteFrames:
	var texture := load(entry["path"]) as Texture2D
	var size := Vector2i(int(entry["frame_size"][0]), int(entry["frame_size"][1]))
	var columns := texture.get_width() / size.x
	var frames := SpriteFrames.new()
	frames.remove_animation(&"default")
	for anim_name: String in entry["animations"]:
		var anim: Dictionary = entry["animations"][anim_name]
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, float(anim.get("fps", 8)))
		frames.set_animation_loop(anim_name, bool(anim.get("loop", true)))
		for index in anim["frames"]:
			var atlas := AtlasTexture.new()
			atlas.atlas = texture
			var i := int(index)
			atlas.region = Rect2(Vector2((i % columns) * size.x, (i / columns) * size.y), size)
			frames.add_frame(anim_name, atlas)
	return frames
