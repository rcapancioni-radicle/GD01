class_name GameConfig
extends Resource
## Run-wide balance values. Edit game_config.tres, not the scripts.

@export_group("Brand")
## Radicle claim and website, shown in the demo, title, leaderboard and finale.
@export var brand_claim: String = "SOFTWARE GESTIONALI"
@export var brand_site: String = "radicle.it"
## Contact page opened by clicking the QR / "PARLIAMONE" (new tab on the web). The QR
## image itself encodes the same page with utm_medium=qr (tools/gen_qr.py).
@export var contact_url: String = "https://radicle.it/contatti/?utm_source=gioco&utm_medium=link&utm_campaign=gd01"
## The click opens the page only in the web build (in the browser: a new tab); at a
## stand the desktop build must not leave the game. On = also on desktop.
@export var contact_link_on_desktop: bool = false
## Where the web game lives: challenge links point here when the page address is
## unknown (desktop builds, tests). In the browser the current page is used.
@export var game_url: String = "https://rcapancioni-radicle.github.io/radicle-gioco/"
## Contact page in the note a player forwards to their manager (tracked apart).
@export var manager_contact_url: String = "https://radicle.it/contatti/?utm_source=gioco&utm_medium=manager&utm_campaign=gd01"
## Sharing (challenge a colleague, tell your manager) exists in the web build; at a
## stand it would only leave the game. On = also on desktop.
@export var share_on_desktop: bool = false

@export_group("Cabinet")
## Free play (events/booths): START works without inserting a coin.
@export var free_play: bool = true
@export var max_credits: int = 9

@export_group("Kiosk")
## Nobody touching the controls for this long during a game -> back to the title (0 = off).
@export var idle_return_seconds: float = 60.0

@export_group("Combo")
## Hits in a row (without being hit) to raise the score multiplier by one.
@export var combo_step: int = 5
@export var combo_max_multiplier: int = 4
## Seconds without a hit before the combo ends.
@export var combo_window: float = 3.0

@export_group("Run")
@export var starting_lives: int = 3
@export var starting_budget: int = 0
@export var max_budget: int = 99999
@export var max_score: int = 999999

@export_group("Bosses")
## Bosses are peers: the player picks the order. Keep ids in alphabetical order.
@export var boss_ids: Array[StringName] = [&"angelo", &"roberto"]
## Attack speed multiplier bonus applied to whichever boss is fought second (same for both).
@export var second_boss_speed_bonus: float = 0.15

@export_group("Mercy")
## Invisible help for struggling players: after this many deaths since the last
## COMMIT, the managers still around lose a hit point and a boss restarts weakened.
## 0 = off.
@export var mercy_deaths: int = 2
@export_range(0.0, 0.9) var mercy_boss_damage: float = 0.25

@export_group("Quick migration")
## Bonus for verifying the restore (standing at the terminal costs time).
@export var migration_verify_bonus: int = 3000

@export_group("Game")
## Silicon Valley icons in the whole game (for the final tally).
@export var icons_total: int = 7
