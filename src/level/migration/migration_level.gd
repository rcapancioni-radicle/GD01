class_name MigrationLevel
extends Level
## MIGRAZIONE IN 90 SECONDI, the quick entry of the web game: carry the data from the
## legacy hall into Radicle's cloud before the deadline. The work itself is the
## message: records collected = data migrated, the restore check is the safe cutover.
## Then a result worth forwarding (MigrationResults).

var restore_verified: bool = false
var results: MigrationResults
## Score to beat from a colleague's link (0 = none).
var to_beat: int = 0


func _ready() -> void:
	tutorial_hints = true
	tally_seconds = 2.5
	to_beat = GameManager.migration_to_beat
	super._ready()
	for node in entities.get_children():
		if node is RestoreCheck:
			(node as RestoreCheck).verified.connect(_on_restore_verified)
	EventBus.banner_requested.emit(tr("MIGRATION_GOAL"))
	Metrics.event(&"quick_start")


func _on_restore_verified() -> void:
	restore_verified = true
	GameManager.add_score(GameManager.config.migration_verify_bonus)
	EventBus.banner_requested.emit(tr("MIGRATION_RESTORE"))


func _after_tally() -> void:
	GameManager.bank_records()
	show_results()


## The outcome: data migrated, time, restore, score; the best is saved.
func show_results() -> MigrationResults:
	var outcome := {
		"data": GameManager.records_percent(),
		"seconds": int(round(deadline - time_left)),
		"verified": restore_verified,
		"score": GameManager.score,
		"to_beat": to_beat,
	}
	outcome.merge(SaveManager.record_migration(GameManager.score))
	Metrics.event(&"quick_finish", {"data": outcome["data"], "seconds": outcome["seconds"]})
	results = MigrationResults.new()
	results.setup(outcome)
	add_child(results)
	results.closed.connect(_on_results_closed)
	return results


func _on_results_closed(next: String) -> void:
	if end_of_level_side_effects:
		SceneLoader.change_scene(next if next != "" else Scenes.after_run())
