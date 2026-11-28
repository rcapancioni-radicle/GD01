class_name TouchAssist
extends Resource
## Help for touchscreen play (phones: no tactile buttons, ~50-100 ms more input lag).
## Active when the touch controls are shown (GameManager.touch_mode). Edit touch_assist.tres.

## Business cards steer toward the nearest manager, also above (no aiming on a phone).
@export var homing_cards: bool = true
## Enemy and boss projectiles move at this fraction of their speed (same paths).
@export_range(0.3, 1.0) var enemy_projectile_speed: float = 0.75
## Parry: a wider window, no pause required before the swing.
@export var parry_window: float = 0.2
@export var parry_rest: float = 0.0
