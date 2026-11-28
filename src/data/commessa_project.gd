class_name CommessaProject
extends Resource
## The kind of project the client buys (COMMESSA mode): each one rewards a different
## way of playing the same rooms. Fast low-code app: finish early. Cloud ERP: no
## regressions (phases without losing a life). Cloud migration: no data left behind.

enum Goal { TIME_LEFT, CLEAN_PHASES, DATA_PERCENT }

@export var id: StringName = &""
@export var name_key: String = ""
## The goal as told in the briefing.
@export var goal_key: String = ""
## The result line, with the measured value (%d).
@export var result_key: String = ""
@export var goal: Goal = Goal.TIME_LEFT
## Bonus per second left / clean phase / percent of data migrated.
@export var points_per_unit: int = 0
## Theme of the first phase (ANALISI) instead of the sector's: a cloud migration
## starts in the legacy machine hall. Empty = the sector's theme.
@export var first_phase_theme: StringName = &""


## What the goal measures for this run (seconds, phases or percent).
func measure(run: CommessaRun) -> int:
	match goal:
		Goal.TIME_LEFT:
			return run.time_left_total
		Goal.CLEAN_PHASES:
			return run.clean_phases
	return GameManager.records_percent()


func bonus(run: CommessaRun) -> int:
	return measure(run) * points_per_unit
