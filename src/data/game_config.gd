class_name GameConfig
extends Resource
## Run-wide balance values. Edit game_config.tres, not the scripts.

@export_group("Brand")
## Radicle claim and website, shown in the demo, title, leaderboard and finale.
@export var brand_claim: String = "CREATORI DI SOFTWARE"
@export var brand_site: String = "radicle.it"

@export_group("Cabinet")
## Free play (events/booths): START works without inserting a coin.
@export var free_play: bool = true
@export var max_credits: int = 9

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

@export_group("Game")
## Silicon Valley icons in the whole game (for the final tally).
@export var icons_total: int = 5
