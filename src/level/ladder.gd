class_name Ladder
extends Area2D
## Climbable area covering a vertical run of ladder cells. Built by Level.
## The area extends TOP_GRAB px above the top so a player standing on the
## platform above can start climbing down.

const TOP_GRAB := 4.0

var _rect: Rect2


func _init() -> void:
	collision_layer = PhysicsLayers.LADDER
	collision_mask = 0
	monitoring = false
	monitorable = true


## `rect` is the ladder in world coordinates (top-left + size).
func setup(rect: Rect2) -> void:
	_rect = rect
	position = rect.position
	var shape := RectangleShape2D.new()
	shape.size = Vector2(rect.size.x, rect.size.y + TOP_GRAB)
	var collision := CollisionShape2D.new()
	collision.shape = shape
	collision.position = Vector2(rect.size.x * 0.5, rect.size.y * 0.5 - TOP_GRAB * 0.5)
	add_child(collision)


func top_y() -> float:
	return global_position.y


func bottom_y() -> float:
	return global_position.y + _rect.size.y


func center_x() -> float:
	return global_position.x + _rect.size.x * 0.5
