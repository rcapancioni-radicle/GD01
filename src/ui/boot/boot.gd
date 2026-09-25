extends Control
## Boot splash: Radicle logo fades in, then the title screen. Any input skips.

const NEXT_SCENE := "res://src/ui/title/title.tscn"
const FADE_TIME := 0.6
const HOLD_TIME := 1.8

var _leaving: bool = false

@onready var _logo: TextureRect = %Logo
@onready var _caption: Label = %Caption


func _ready() -> void:
	_caption.text = tr("BOOT_PRESENTS")
	_logo.modulate.a = 0.0
	_caption.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_logo, "modulate:a", 1.0, FADE_TIME)
	tween.tween_property(_caption, "modulate:a", 1.0, FADE_TIME * 0.5)
	tween.tween_interval(HOLD_TIME)
	tween.tween_callback(_go_next)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed() and not event.is_echo():
		_go_next()


func _go_next() -> void:
	if _leaving:
		return
	_leaving = true
	SceneLoader.change_scene(NEXT_SCENE)
