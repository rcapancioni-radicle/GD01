class_name BossBar
extends VBoxContainer
## The partner's name and health bar, driven by EventBus boss signals.

const WIDTH := 200.0

var _name: Label
var _fill: ColorRect


func _ready() -> void:
	position = Vector2(92, 36)
	visible = false
	_name = Label.new()
	_name.add_theme_color_override(&"font_color", Palette.RADICLE_RED)
	add_child(_name)
	var frame := ColorRect.new()
	frame.color = Palette.INK
	frame.custom_minimum_size = Vector2(WIDTH, 6)
	add_child(frame)
	_fill = ColorRect.new()
	_fill.color = Palette.RADICLE_RED
	_fill.size = Vector2(WIDTH, 6)
	frame.add_child(_fill)
	EventBus.boss_started.connect(_on_boss_started)
	EventBus.boss_health_changed.connect(_on_boss_health_changed)


## 0..1, or -1 when hidden.
func ratio() -> float:
	return _fill.size.x / WIDTH if visible else -1.0


func _on_boss_started(title: String, _maximum: int) -> void:
	_name.text = title
	_fill.size.x = WIDTH
	visible = true


func _on_boss_health_changed(current: int, maximum: int) -> void:
	_fill.size.x = WIDTH * current / maximum
	if current <= 0:
		get_tree().create_timer(1.5).timeout.connect(hide)
