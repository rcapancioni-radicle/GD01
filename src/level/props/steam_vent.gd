class_name SteamVent
extends Hitbox
## Steam vent of the legacy machine hall (map '~'): a brass floor grate that hisses,
## puffs a warning, then blows a column of steam that hurts. Its rhythm is the rule
## of the zone: wait for the puff, pass in the pause. Vents next to each other run
## out of phase (the offset comes from the column).

enum Phase { REST, WARN, BLOW }

## Seconds of each phase.
@export var rest_time: float = 2.0
@export var warn_time: float = 0.6
@export var blow_time: float = 1.0
## Height of the column of steam.
@export var height: float = 52.0

var phase: Phase = Phase.REST
var _time: float = 0.0
var _clock: float = 0.0

@onready var _shape: CollisionShape2D = $Shape


func _ready() -> void:
	parryable = false
	z_index = 1
	light_mask = 0
	(_shape.shape as RectangleShape2D).size = Vector2(12, height)
	_shape.position = Vector2(0, -height * 0.5 - 2)
	_set_phase(Phase.REST)


func configure_from_map(_map: LevelMap, cell: Vector2i) -> void:
	_time = fmod(cell.x * 0.9, rest_time + warn_time + blow_time)


func _physics_process(delta: float) -> void:
	_clock += delta
	_time += delta
	var length: float = [rest_time, warn_time, blow_time][phase]
	if _time >= length:
		_time -= length
		_set_phase(((phase + 1) % 3) as Phase)
	queue_redraw()


func _set_phase(next: Phase) -> void:
	phase = next
	active = phase == Phase.BLOW
	if phase == Phase.BLOW:
		activate()
		if is_visible_in_tree() and _on_screen():
			AudioManager.sfx(&"steam", 0.1, -4.0)
	else:
		deactivate()


func _on_screen() -> bool:
	var rect := get_viewport_rect()
	var pos := get_global_transform_with_canvas().origin
	return rect.grow(32).has_point(pos)


func _draw() -> void:
	# The grate (brass rim, dark slots).
	draw_rect(Rect2(-7, -3, 14, 3), Color("#6B5020"))
	draw_rect(Rect2(-7, -3, 14, 1), Color("#F0D584"))
	for x in range(-5, 6, 3):
		draw_rect(Rect2(x, -2, 1, 2), Color("#1A1410"))
	match phase:
		Phase.WARN:
			# A few small puffs: the warning.
			for i in 3:
				var t := fmod(_clock * 1.6 + i * 0.33, 1.0)
				var y := -4.0 - t * 14.0
				_puff(Vector2(sin(_clock * 5.0 + i) * 2.0, y), 2.0 + t * 2.0, 0.75 * (1.0 - t))
		Phase.BLOW:
			var k := minf(_time / 0.12, 1.0)   # the jet shoots up fast
			for i in 9:
				var t := fmod(_clock * 2.4 + i / 9.0, 1.0)
				var y := -4.0 - t * height * k
				var x := sin(_clock * 9.0 + i * 1.7) * (1.0 + t * 3.0)
				_puff(Vector2(x, y), 3.0 + t * 4.0, 0.9 - t * 0.5)


## A crisp pixel-art puff: grey rim, white core; it thins out (not fades) as it rises.
func _puff(at: Vector2, r: float, alpha: float) -> void:
	var a := 1.0 if alpha > 0.55 else 0.6
	draw_circle(at.round(), roundf(r), Color(0.72, 0.7, 0.68, a), true, -1.0, false)
	if r >= 2.5:
		draw_circle(at.round() + Vector2(1, -1), roundf(r) - 1.0, Color(0.97, 0.96, 0.93, a), true, -1.0, false)
