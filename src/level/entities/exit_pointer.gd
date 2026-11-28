class_name ExitPointer
extends Node2D
## "Now go there": a gold arrow bouncing over the elevator once the floor's partner is
## beaten, and the same arrow on the edge of the screen, pointing the way, while the
## elevator is out of sight. Play-tested: after the boss nobody knew what to do.

const COLOR := Color(1.0, 0.86, 0.3)
const INK := Color(0.04, 0.05, 0.07)
## Over the elevator (its top is 48 px up).
const ABOVE := Vector2(0, -64)
const EDGE_MARGIN := 14.0

var _t: float = 0.0
var _edge: Node2D


func _ready() -> void:
	z_index = 2
	light_mask = 0
	var layer := CanvasLayer.new()
	layer.layer = 5
	add_child(layer)
	_edge = Node2D.new()
	layer.add_child(_edge)
	_edge.draw.connect(_draw_edge)


func _process(delta: float) -> void:
	_t += delta
	queue_redraw()
	_edge.queue_redraw()


func _draw() -> void:
	if fmod(_t, 0.8) < 0.65:
		_arrow(self, ABOVE + Vector2(0, roundf(sin(_t * 6.0) * 3.0)), Vector2.DOWN)


## The edge arrow, in screen coordinates, when the elevator is off screen.
func _draw_edge() -> void:
	var screen := get_viewport_rect().size
	var at := get_global_transform_with_canvas() * (ABOVE * 0.5)
	if Rect2(Vector2.ZERO, screen).grow(-8).has_point(at):
		return
	var center := screen * 0.5
	var dir := (at - center).normalized()
	var pos := Vector2(clampf(at.x, EDGE_MARGIN, screen.x - EDGE_MARGIN), clampf(at.y, EDGE_MARGIN + 16, screen.y - EDGE_MARGIN))
	if fmod(_t, 0.6) < 0.45:
		_arrow(_edge, pos.round(), dir)


## A chunky arrow (outlined triangle + stem) pointing along `dir`.
static func _arrow(canvas: CanvasItem, at: Vector2, dir: Vector2) -> void:
	var side := Vector2(-dir.y, dir.x)
	var tip := at + dir * 7.0
	var base := at - dir * 1.0
	var head := PackedVector2Array([tip, base + side * 7.0, base - side * 7.0])
	var ink := PackedVector2Array([tip + dir * 1.5, base + side * 8.5 - dir, base - side * 8.5 - dir])
	canvas.draw_colored_polygon(ink, INK)
	canvas.draw_colored_polygon(head, COLOR)
	var stem := Rect2(-2.0, -2.0, 4.0, 4.0)
	for k in 3:
		var c := base - dir * (2.5 + k * 2.0)
		canvas.draw_rect(Rect2(c + stem.position - Vector2(1, 1), stem.size + Vector2(2, 2)), INK)
		canvas.draw_rect(Rect2(c + stem.position, stem.size), COLOR)
