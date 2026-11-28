extends CanvasLayer
## Scene transitions with a fade to black. Usage: SceneLoader.change_scene("res://...tscn")

signal transition_finished

const FADE_COLOR := Color.BLACK

var _fade: ColorRect
var _busy: bool = false


func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	_fade = ColorRect.new()
	_fade.color = FADE_COLOR
	_fade.modulate.a = 0.0
	_fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_fade)
	get_tree().root.add_child.call_deferred(RotateHint.new())   # phones held upright


func is_busy() -> bool:
	return _busy


func change_scene(path: String, duration: float = 0.3) -> void:
	if _busy:
		return
	_busy = true
	await _fade_to(1.0, duration)
	# A scene may leave the tree paused (pause menu, store, continue): never carry it over.
	get_tree().paused = false
	var error := get_tree().change_scene_to_file(path)
	if error != OK:
		push_error("SceneLoader: cannot load %s (error %d)" % [path, error])
	# Let the new scene enter the tree before fading back in.
	await get_tree().process_frame
	await get_tree().process_frame
	await _fade_to(0.0, duration)
	_busy = false
	transition_finished.emit()


func _fade_to(alpha: float, duration: float) -> void:
	var tween := create_tween()
	tween.tween_property(_fade, "modulate:a", alpha, duration)
	await tween.finished
