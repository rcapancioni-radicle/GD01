class_name CommessaLevel
extends Level
## One phase of a commessa (COMMESSA mode). The map is built from chunks by
## CommessaBuilder; after the tally comes the module choice (then the next
## phase), or, after the go-live, the delivery results.

var config: CommessaConfig = CommessaConfig.default()
var run: CommessaRun
var module_select: ModuleSelect
var results: CommessaResults
var _lives_lost: int = 0


func _ready() -> void:
	run = GameManager.commessa
	if run == null:
		# Launched directly (editor, tests): a default commessa.
		run = CommessaRun.create(config, 1, false)
		run.triangle = config.triangles[0]
		GameManager.commessa = run
	map_text = CommessaBuilder.build(run, config)
	level_id = StringName("commessa_%d" % (run.phase + 1))
	tally_title_key = "COMMESSA_TALLY_%d" % (run.phase + 1)
	tutorial_hints = run.phase == 0
	super._ready()
	EventBus.banner_requested.emit(tr("COMMESSA_PHASE_%d" % (run.phase + 1)))


func _on_player_died() -> void:
	_lives_lost += 1
	super._on_player_died()


func complete() -> void:
	if not completed:
		run.finish_phase(int(time_left), _lives_lost)
	super.complete()


func _after_tally() -> void:
	GameManager.bank_records()
	if run.is_last_phase():
		show_results()
	else:
		show_module_select()


func show_module_select() -> ModuleSelect:
	module_select = ModuleSelect.new()
	module_select.offers = run.module_offers(config)
	module_select.owned = run.modules
	add_child(module_select)
	module_select.chosen.connect(_on_module_chosen)
	return module_select


func _on_module_chosen(module: CommessaModule) -> void:
	run.pick_module(module)
	run.phase += 1
	if end_of_level_side_effects:
		SceneLoader.change_scene(Scenes.COMMESSA)


## The go-live is done: the project's goal adds its bonus, the triangle multiplies
## the score, the bests are saved.
func show_results() -> CommessaResults:
	var goal := run.project_bonus()
	GameManager.add_score(goal)
	var base := GameManager.score
	var bonus := roundi(base * (run.score_multiplier() - 1.0))
	GameManager.add_score(bonus)
	var saved := SaveManager.record_commessa(GameManager.score, run.seed_value if run.daily else 0)
	results = CommessaResults.new()
	results.setup(run, base, bonus, saved, goal)
	add_child(results)
	results.closed.connect(_on_results_closed)
	return results


func _on_results_closed() -> void:
	if end_of_level_side_effects:
		SceneLoader.change_scene(Scenes.after_run())
