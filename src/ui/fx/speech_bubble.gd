class_name SpeechBubble
extends PanelContainer
## Short line above a character ("HAI UN MINUTO?"). White box, black border.

const OFFSET_Y := 12.0

var _label: Label


func _init() -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = Color.WHITE
	style.border_color = Color("#141414")
	style.set_border_width_all(1)
	style.set_content_margin_all(2)
	add_theme_stylebox_override(&"panel", style)
	_label = Label.new()
	_label.add_theme_color_override(&"font_color", Color("#141414"))
	add_child(_label)
	z_index = 60
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_to_group(&"speech_bubbles")


## Shows `text` centered above `anchor_offset` (local to `owner_node`, which
## must not be mirrored) for `seconds`.
static func show_line(owner_node: Node2D, text: String, anchor_offset: Vector2, seconds: float = 1.1) -> SpeechBubble:
	var bubble := SpeechBubble.new()
	bubble._label.text = text
	owner_node.add_child(bubble)
	bubble.reset_size()
	bubble.position = (anchor_offset - Vector2(bubble.size.x * 0.5, bubble.size.y + OFFSET_Y)).round()
	bubble.keep_on_screen()
	owner_node.get_tree().create_timer(seconds).timeout.connect(bubble.queue_free)
	return bubble


## Shifts the bubble horizontally so it stays inside the visible screen.
func keep_on_screen(margin: float = 2.0) -> void:
	var view := get_viewport().get_canvas_transform().affine_inverse() * get_viewport().get_visible_rect()
	var left := view.position.x + margin
	var right := view.end.x - margin - size.x
	if right >= left:
		global_position.x = roundf(clampf(global_position.x, left, right))
