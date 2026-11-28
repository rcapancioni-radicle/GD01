class_name UiKit
extends RefCounted
## Builders for the recurring UI pieces (labels, panels, veils, sprites), so
## every screen shares the same look. Screen coordinates are in SCREEN units.

const SCREEN := Vector2(384, 224)


## A label added to `parent`. Centered labels span the whole screen width.
static func label(parent: Node, text: String, at: Vector2, color: Color = Color.WHITE,
		font_size: int = 8, centered: bool = true) -> Label:
	var l := Label.new()
	l.text = text
	l.position = at
	l.add_theme_color_override(&"font_color", color)
	if font_size != 8:
		l.add_theme_font_size_override(&"font_size", font_size)
	if centered:
		l.size = Vector2(SCREEN.x - at.x * 2.0, font_size)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	parent.add_child(l)
	return l


## QR code to Radicle's contact page (tools/gen_qr.py), drawn at 2x.
const CONTACT_QR := "res://assets/brand/qr_radicle.png"


## On-screen size of the contact QR (it grows with the length of the URL).
static func contact_qr_size() -> Vector2:
	return (load(CONTACT_QR) as Texture2D).get_size() * 2.0


## True where a click on the QR opens the contact page (the web build, see GameConfig).
static func contact_link_enabled() -> bool:
	return OS.has_feature("web") or GameManager.config.contact_link_on_desktop


## The contact QR at `at` (top-left) with its call to action just above it. Where
## links are enabled, clicking (or tapping) either opens the contact page.
static func contact_qr(parent: Node, at: Vector2) -> TextureRect:
	var qr := TextureRect.new()
	qr.texture = load(CONTACT_QR)
	qr.scale = Vector2(2, 2)
	qr.position = at
	parent.add_child(qr)
	var cta := label(parent, parent.tr("QR_CTA"), at + Vector2(0, -10), Palette.GOLD, 8, false)
	cta.size = Vector2(contact_qr_size().x, 8)
	cta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if contact_link_enabled():
		for control: Control in [qr, cta]:
			control.mouse_filter = Control.MOUSE_FILTER_STOP
			control.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
			control.gui_input.connect(_on_contact_input)
	return qr


## True for a click/tap on the contact QR (or its call to action) where links are
## enabled: screens that leave on "any key" ignore it, the click opens the page.
static func is_contact_click(event: InputEvent, qr: TextureRect) -> bool:
	if qr == null or not contact_link_enabled() or not (event is InputEventMouseButton or event is InputEventScreenTouch):
		return false
	var area := Rect2(qr.global_position + Vector2(0, -10), contact_qr_size() + Vector2(0, 10))
	return area.has_point(qr.get_viewport().get_canvas_transform().affine_inverse() * event.position)


static func _on_contact_input(event: InputEvent) -> void:
	var click := event as InputEventMouseButton
	var tap := event as InputEventScreenTouch
	if (click and click.pressed and click.button_index == MOUSE_BUTTON_LEFT) or (tap and tap.pressed):
		Metrics.event(&"contact_click")
		OS.shell_open(GameManager.config.contact_url)   # web: a new tab


## Adds a dark outline to a label (text over busy backgrounds).
static func outline(l: Label, color: Color = Palette.INK, size: int = 4) -> Label:
	l.add_theme_color_override(&"font_outline_color", color)
	l.add_theme_constant_override(&"outline_size", size)
	return l


static func panel_style(border: Color = Palette.RADICLE_RED, background: Color = Palette.PANEL,
		margin: float = 8.0, border_width: int = 1) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = background
	style.border_color = border
	style.set_border_width_all(border_width)
	style.set_content_margin_all(margin)
	return style


static func panel(parent: Node, at: Vector2, min_size: Vector2, border: Color = Palette.RADICLE_RED) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override(&"panel", panel_style(border))
	p.position = at
	p.custom_minimum_size = min_size
	parent.add_child(p)
	return p


## Full-screen dark veil (behind overlays).
static func veil(parent: Node, alpha: float = 0.9) -> ColorRect:
	var v := ColorRect.new()
	v.color = Color(0.03, 0.04, 0.07, alpha)
	v.size = SCREEN
	parent.add_child(v)
	return v


static func sprite(parent: Node, sheet_id: StringName, at: Vector2, animation: StringName = &"idle") -> AnimatedSprite2D:
	var s := SpriteSheets.make(sheet_id, animation, at)
	parent.add_child(s)
	return s


static func background(parent: Node, path: String, tint: Color = Color.WHITE) -> TextureRect:
	var bg := TextureRect.new()
	bg.texture = load(path)
	bg.modulate = tint
	parent.add_child(bg)
	return bg
