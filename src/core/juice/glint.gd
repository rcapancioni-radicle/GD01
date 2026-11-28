class_name Glint
extends Node2D
## "You can use this": a small four-point sparkle that pops now and then on an
## interactive object (bins, cabinets, COMMIT terminals, frozen icons, Store, exit).
## Decorations never glint (see Deco), so the rule reads at a glance.

const DURATION := 0.4
const COLOR := Color(1.0, 0.86, 0.3)   # warm gold arms, white core

## Where the sparkle may appear, in the parent's coordinates.
var area: Rect2 = Rect2(-6, -16, 12, 12)
## Average seconds between two sparkles.
var period: float = 1.8

var _rng := RandomNumberGenerator.new()
var _wait: float = 0.0
var _t: float = -1.0


## Adds a glint to `parent` over `area` (parent coordinates).
static func attach(parent: Node2D, glint_area: Rect2, every: float = 1.8) -> Glint:
	var glint := Glint.new()
	glint.area = glint_area
	glint.period = every
	parent.add_child(glint)
	return glint


func _ready() -> void:
	z_index = 1
	light_mask = 0
	_rng.seed = hash(get_parent().position) if get_parent() is Node2D else 0
	_wait = _rng.randf_range(0.2, period)


func _process(delta: float) -> void:
	if _t >= 0.0:
		_t += delta
		if _t >= DURATION:
			_t = -1.0
		queue_redraw()
		return
	_wait -= delta
	if _wait <= 0.0:
		_t = 0.0
		_wait = period * _rng.randf_range(0.7, 1.3)
		position = (area.position + Vector2(_rng.randf() * area.size.x, _rng.randf() * area.size.y)).round()
		queue_redraw()


func _draw() -> void:
	if _t < 0.0:
		return
	var k := sin(PI * _t / DURATION)
	var arm := roundf(1.0 + 3.0 * k)
	var c := Color(COLOR, k)
	draw_rect(Rect2(0, -arm, 1, arm * 2 + 1), c)
	draw_rect(Rect2(-arm, 0, arm * 2 + 1, 1), c)
	draw_rect(Rect2(0, 0, 1, 1), Color(1, 1, 1, k))
