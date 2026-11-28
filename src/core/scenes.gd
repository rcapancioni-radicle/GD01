class_name Scenes
extends RefCounted
## Scene paths used by the game flow (title -> level -> game over / tally ->
## initials -> leaderboard -> title; attract mode: title -> leaderboard -> demo).

const TITLE := "res://src/ui/title/title.tscn"
const LEVEL_1 := "res://src/level/level_1/level_1.tscn"
const LEADERBOARD := "res://src/ui/leaderboard/leaderboard.tscn"
const INITIALS := "res://src/ui/initials/initials_entry.tscn"
const DEMO := "res://src/ui/attract/attract_demo.tscn"
const HOW_TO_PLAY := "res://src/ui/howto/how_to_play.tscn"
## Radicle atrium, where the client comes back between the two partners.
const HUB := "res://src/level/hub/hub.tscn"
const FINALE := "res://src/ui/finale/finale.tscn"
## COMMESSA mode: the briefing (project triangle), then each phase.
const COMMESSA_BRIEFING := "res://src/ui/commessa/commessa_briefing.tscn"
const COMMESSA := "res://src/level/commessa/commessa_level.tscn"
## MIGRAZIONE IN 90 SECONDI: the quick entry (web).
const MIGRATION := "res://src/level/migration/migration_level.tscn"
## Each partner's floor (the order is up to the player).
const BRANCHES := {
	&"angelo": "res://src/level/datacenter/datacenter.tscn",
	&"roberto": "res://src/level/sales/sales.tscn",
}


## After a run (game over or level complete): initials if it's a high score,
## then the leaderboard.
static func after_run() -> String:
	if SaveManager.is_high_score(GameManager.score):
		GameManager.pending_score = GameManager.score
		return INITIALS
	GameManager.last_rank = -1
	return LEADERBOARD
