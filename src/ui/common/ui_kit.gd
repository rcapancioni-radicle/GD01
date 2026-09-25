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
	var s := AnimatedSprite2D.new()
	s.sprite_frames = SpriteSheets.get_frames(sheet_id)
	s.play(animation)
	s.position = at
	parent.add_child(s)
	return s


static func background(parent: Node, path: String, tint: Color = Color.WHITE) -> TextureRect:
	var bg := TextureRect.new()
	bg.texture = load(path)
	bg.modulate = tint
	parent.add_child(bg)
	return bg
