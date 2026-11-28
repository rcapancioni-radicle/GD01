extends Deco
## Ceiling neon: hangs from the top of its cell. In the archive some lamps
## flicker (chosen deterministically from the cell, see configure_from_map); in the
## legacy machine hall it is a warm bulb in a brass cage.

@export var flicker: bool = false
@export var bulb: bool = false

var _time: float = 0.0
var _next_blink: float = 1.0


func _ready() -> void:
	sheet_id = &"bulb" if bulb else &"neon"
	light_color = Color("#FFC870") if bulb else Color("#DDE8FF")
	light_energy = 0.75 if bulb else 1.0
	light_radius = 96.0 if bulb else 110.0
	light_offset = Vector2(0, 56)
	decor = false            # a light source, not furniture
	super()
	# Hang from the top of the cell instead of standing on its bottom.
	for child in get_children():
		(child as Node2D).position.y -= 16.0 - SpriteSheets.frame_size(sheet_id).y


func configure_from_map(map: LevelMap, cell: Vector2i) -> void:
	var theme := map.theme_at(cell.x)
	bulb = theme == &"legacy"
	flicker = theme in [&"archive", &"legacy"] and (cell.x * 7 + cell.y * 3) % 3 == 0


func _process(delta: float) -> void:
	if not flicker:
		return
	_time += delta
	if _time >= _next_blink:
		_time = 0.0
		var off := visible and randf() < 0.5
		light.enabled = not off
		modulate = Color(0.5, 0.5, 0.5) if off else Color.WHITE
		_next_blink = randf_range(0.04, 0.12) if off else randf_range(0.3, 2.0)
