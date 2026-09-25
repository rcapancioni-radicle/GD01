class_name Scenes
extends RefCounted
## Scene paths used by the game flow (title -> level -> game over / tally ->
## initials -> leaderboard -> title; attract mode: title -> leaderboard -> demo).

const TITLE := "res://src/ui/title/title.tscn"
const LEVEL_1 := "res://src/level/level_1/level_1.tscn"
const LEADERBOARD := "res://src/ui/leaderboard/leaderboard.tscn"
const INITIALS := "res://src/ui/initials/initials_entry.tscn"
const DEMO := "res://src/ui/attract/attract_demo.tscn"


## After a run (game over or level complete): initials if it's a high score,
## then the leaderboard.
static func after_run() -> String:
	if SaveManager.is_high_score(GameManager.score):
		GameManager.pending_score = GameManager.score
		return INITIALS
	GameManager.last_rank = -1
	return LEADERBOARD
