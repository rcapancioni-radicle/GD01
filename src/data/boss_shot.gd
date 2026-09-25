class_name BossShot
extends Resource
## One projectile of a boss volley (see states/volley.gd). X values are
## mirrored by the boss facing and scaled by its speed multiplier.

## Sprite id (sprites.json) or a text token such as "GET".
@export var look: String = "quote"
@export var token_color: Color = Color("#38C8E0")
@export var velocity: Vector2 = Vector2(200, 0)
## Lob: the horizontal speed comes from the distance to the client (clamped).
@export var aim_at_player: bool = false
@export var fall_gravity: float = 0.0
## Boomerang: flies back after this many seconds (-1 = never).
@export var return_after: float = -1.0
@export var breaks_on_world: bool = true
## Radians per second toward the client (0 = straight).
@export var homing_turn: float = 0.0
@export var lifetime: float = 4.0
## Spawn point relative to the boss feet.
@export var offset: Vector2 = Vector2(22, -52)
@export var sfx: StringName = &"throw"
