class_name Lights
extends RefCounted
## 2D light helpers. One shared radial gradient texture, generated in code.

static var _radial: GradientTexture2D


static func clear_cache() -> void:
	_radial = null


static func radial_texture() -> GradientTexture2D:
	if _radial == null:
		var gradient := Gradient.new()
		gradient.set_color(0, Color(1, 1, 1, 1))
		gradient.set_color(1, Color(1, 1, 1, 0))
		gradient.add_point(0.45, Color(1, 1, 1, 0.45))
		_radial = GradientTexture2D.new()
		_radial.gradient = gradient
		_radial.fill = GradientTexture2D.FILL_RADIAL
		_radial.fill_from = Vector2(0.5, 0.5)
		_radial.fill_to = Vector2(1.0, 0.5)
		_radial.width = 128
		_radial.height = 128
	return _radial


## Point light of `radius` pixels.
static func point(color: Color, energy: float, radius: float) -> PointLight2D:
	var light := PointLight2D.new()
	light.texture = radial_texture()
	light.color = color
	light.energy = energy
	light.texture_scale = radius * 2.0 / 128.0
	return light
