class_name RotateHint
extends CanvasLayer
## Phones held upright (a LinkedIn link opens in portrait): the landscape game would be
## a thin strip, so the screen says "rotate the phone" and the game waits, paused.
## Only on touch devices. Added once by SceneLoader; it survives scene changes and
## re-pauses if a scene change unpaused the tree while the phone is still upright.

## Active on this device (touchscreen). Tests switch it on.
var enabled: bool = false

var _paused_by_me: bool = false


func _init() -> void:
	layer = 110
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false


func _ready() -> void:
	enabled = DisplayServer.is_touchscreen_available()
	UiKit.veil(self, 1.0)
	UiKit.label(self, tr("ROTATE_HINT"), Vector2(0, UiKit.SCREEN.y * 0.5 - 8), Palette.GOLD, 16)


func _process(_delta: float) -> void:
	if enabled:
		apply_size(Vector2(DisplayServer.window_get_size()))


## Shows the hint and pauses the game while `size` is portrait; undoes it after.
func apply_size(size: Vector2) -> void:
	var portrait := enabled and size.x < size.y
	if portrait:
		visible = true
		if not get_tree().paused:
			get_tree().paused = true
			_paused_by_me = true
	elif visible:
		visible = false
		if _paused_by_me:
			get_tree().paused = false
		_paused_by_me = false
