class_name BrandMark
extends Deco
## Radicle's mark on the walls (map 'Z'), dressed in the material of the zone: a brass
## plaque in the lobby, a poster in the open space, a spray stencil in the archive, a
## riveted maker's plate in the legacy hall, a backlit panel at Radicle. One per zone:
## present, never in the way (behind the actors, no glint, not interactive).

## Theme -> animation in the brand_marks sheet (themes without their own reuse a cousin).
const LOOK := {
	&"lobby": &"lobby", &"office": &"office", &"classic": &"office", &"sales": &"office",
	&"archive": &"archive", &"warehouse": &"archive",
	&"legacy": &"legacy",
	&"radicle": &"radicle", &"datacenter": &"radicle",
}


func _init() -> void:
	sheet_id = &"brand_marks"
	animation = &"office"
	decor = false


func configure_from_map(map: LevelMap, cell: Vector2i) -> void:
	animation = LOOK.get(map.theme_at(cell.x), &"office")
	if animation == &"radicle":
		light_color = Color("#9FB4FF")
		light_energy = 0.6
		light_radius = 40.0
