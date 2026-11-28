class_name Deco
extends Node2D
## Static decoration drawn from a sprite sheet, optionally with a glow
## (an empty sheet_id makes a light-only node, e.g. the glow of the roots).
## Placed with its feet on the cell bottom, behind the actors.

@export var sheet_id: StringName = &"plant"
@export var animation: StringName = &"idle"
@export var light_color: Color = Color(0, 0, 0, 0)
@export var light_energy: float = 0.8
@export var light_radius: float = 24.0
@export var light_offset: Vector2 = Vector2.ZERO
## Plain furniture (monitor, plant, filing cabinet...) is drawn a step darker, no
## outline, no glint: it reads as background. Off for landmarks (Store sign, Database).
@export var decor: bool = true

## Tint of plain furniture.
const DECOR_TINT := Color(0.68, 0.7, 0.76)

var light: PointLight2D


func _ready() -> void:
	z_index = -1
	var center := Vector2.ZERO
	if sheet_id != &"":
		var sprite := SpriteSheets.make(sheet_id, animation)
		center = Vector2(0, -SpriteSheets.frame_size(sheet_id).y * 0.5)
		sprite.position = center
		sprite.name = "Sprite"
		if decor:
			sprite.self_modulate = DECOR_TINT
		add_child(sprite)
	if light_color.a > 0.0:
		light = Lights.point(light_color, light_energy, light_radius)
		light.position = center + light_offset
		add_child(light)
