class_name PlayerStats
extends Resource
## Player tuning values (pixels, seconds). Edit player_stats.tres.

@export_group("Run")
@export var run_speed: float = 96.0
@export var ground_accel: float = 900.0
@export var ground_friction: float = 1200.0
@export var air_accel: float = 600.0

@export_group("Jump")
## Initial jump speed (negative = up). Height ~ v^2 / (2 * gravity).
@export var jump_velocity: float = -300.0
@export var gravity: float = 900.0
@export var fall_gravity_multiplier: float = 1.4
@export var max_fall_speed: float = 320.0
## Vertical speed multiplier when jump is released early (variable height).
@export var jump_cut: float = 0.45
@export var coyote_time: float = 0.08
@export var jump_buffer_time: float = 0.1
## Seconds the one-way platforms are ignored after "down + jump".
@export var drop_through_time: float = 0.25

@export_group("Ladder")
@export var climb_speed: float = 60.0
## Horizontal speed when jumping off a ladder.
@export var ladder_jump_speed: float = 60.0

@export_group("Health")
@export var max_health: int = 5
@export var invulnerability_time: float = 1.0
@export var hurt_time: float = 0.35
@export var knockback: Vector2 = Vector2(90.0, -140.0)
@export var death_delay: float = 1.2
@export var hurt_hit_stop: float = 0.08
@export var hurt_shake: float = 0.45

@export_group("Attack")
@export var attack_duration: float = 0.28
@export var melee_active_start: float = 0.06
@export var melee_active_end: float = 0.18
@export var melee_damage: int = 2
@export var melee_hit_stop: float = 0.06
## Business cards are thrown together with the swing (Black Tiger style).
@export var card_throw_time: float = 0.06
## Shorter than a swing (0.28 s): every swing throws a card (play-tested: "shoot more").
@export var card_cooldown: float = 0.2
@export var card_damage: int = 1
@export var card_speed: float = 240.0
@export var card_lifetime: float = 0.6
## Radicle CRM: cards steer toward managers (radians per second).
@export var card_homing_turn: float = 7.0
@export var card_homing_range: float = 160.0

## "Contratto firmato" (beating Roberto): a shield that stops one hit, then recharges.
@export var contract_recharge: float = 8.0

@export_group("Dash")
## Short burst with i-frames: the "dash" button or a double tap on a direction.
@export var dash_speed: float = 250.0
@export var dash_time: float = 0.16
@export var dash_iframes: float = 0.2
@export var dash_cooldown: float = 0.45
## Max seconds between the two taps of a double tap.
@export var double_tap_window: float = 0.22
## Double tap also on keyboard/gamepad (they have a dash button; off avoids accidental
## dashes from short taps). With the touch controls shown it is always on.
@export var double_tap_on_keys: bool = false

@export_group("Charged swing")
## Keep attack held after a swing to charge (you can walk and jump meanwhile).
## Released after `charge_time` (level 1) or `charge_full_time` (level 2): a charged
## swing plus the "proposta irrinunciabile", a big card that flies through managers.
@export var charge_time: float = 0.35
@export var charge_full_time: float = 0.9
## Walking speed while charging (fraction of run_speed).
@export var charge_move_factor: float = 0.55
## Level 1 and level 2 shot.
@export var shot_damage: Array[int] = [4, 8]
@export var shot_knockback: Array[float] = [1.6, 2.6]
@export var shot_speed: float = 300.0
@export var shot_lifetime: float = 1.4
@export var charged_damage: int = 5
@export var charged_knockback: float = 2.4
@export var charged_hit_stop: float = 0.12
@export var charged_duration: float = 0.36
@export var charged_active_end: float = 0.24
@export var charged_reach: Vector2 = Vector2(1.6, 1.5)

@export_group("Parry")
## "Obiezione gestita": a hit that lands in the first moments of a swing is parried.
@export var parry_window: float = 0.12
## The window opens only on a swing started after this long without swinging: a
## parry is a timed choice, mashing attack doesn't parry.
@export var parry_rest: float = 0.35
@export var parry_iframes: float = 0.35
@export var parry_hit_stop: float = 0.1
@export var parry_score: int = 100
@export var parry_stagger: float = 1.6

@export_group("SELECT (Radicle DB)")
@export var select_damage: int = 2
@export var select_length: float = 220.0
@export var select_duration: float = 0.3
@export var select_cooldown: float = 2.5
