class_name CommessaBriefing
extends Control
## COMMESSA briefing: the client's sector, who waits at the go-live, then the
## project triangle ("time, budget, quality: pick two"). Cancel goes back to the title.

## Disabled by tests, which must not replace the running scene.
@export var change_scene_on_choice: bool = true

var run: CommessaRun
var choice: CardChoice


func _ready() -> void:
	get_tree().paused = false
	run = GameManager.commessa
	if run == null:
		run = CommessaRun.create(CommessaConfig.default(), randi(), false)
		GameManager.commessa = run
	UiKit.background(self, "res://assets/backgrounds/skyline_far.png", Color(0.45, 0.45, 0.55))
	var heading := tr("COMMESSA_TITLE")
	if run.challenge_score > 0:
		heading = tr("COMMESSA_CHALLENGE_TITLE")
	elif run.daily:
		heading = tr("COMMESSA_DAILY_TITLE") % _date(run.seed_value)
	UiKit.label(self, heading, Vector2(0, 8), Palette.RADICLE_RED, 16)
	UiKit.label(self, tr("COMMESSA_CLIENT") % tr(run.sector.name_key), Vector2(0, 25), Palette.GOLD)
	UiKit.label(self, tr(run.sector.brief_key), Vector2(0, 34))
	if run.project:
		UiKit.label(self, tr("COMMESSA_PROJECT") % tr(run.project.name_key), Vector2(0, 46), Palette.GOLD)
		UiKit.label(self, tr(run.project.goal_key), Vector2(0, 55))
	UiKit.label(self, tr("COMMESSA_PHASES"), Vector2(0, 65), Palette.STEEL)
	UiKit.label(self, tr("COMMESSA_GOLIVE") % tr("SELECT_%s_ROLE" % String(run.boss_id).to_upper()), Vector2(0, 74), Palette.STEEL)
	UiKit.sprite(self, run.boss_id, Vector2(34, 150)).flip_h = true
	UiKit.sprite(self, GameManager.client_skin, Vector2(350, 174), &"idle")
	choice = CardChoice.new()
	choice.title = tr("COMMESSA_TRIANGLE")
	choice.card_top = 104.0
	choice.pause_tree = false
	choice.veil = false
	for t in CommessaConfig.default().triangles:
		choice.cards.append({"title": tr(t.name_key), "lines": [tr(t.cost_key)],
				"footer": tr("COMMESSA_SCORE_MULT") % ("%.2f" % t.score_multiplier)})
	choice.index = 1
	add_child(choice)
	choice.picked.connect(_on_picked)
	if run.challenge_score > 0:
		UiKit.label(self, tr("COMMESSA_TO_BEAT") % run.challenge_score, Vector2(0, 212), Palette.GOLD)
	elif run.daily:
		var best := SaveManager.daily_best(run.seed_value)
		if best > 0:
			UiKit.label(self, "%s %d" % [tr("COMMESSA_RESULTS_DAILY"), best], Vector2(0, 212), Palette.CYAN)
	AudioManager.music(&"title")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"ui_cancel") and change_scene_on_choice and not SceneLoader.is_busy():
		GameManager.commessa = null
		SceneLoader.change_scene(Scenes.TITLE)


func _on_picked(i: int) -> void:
	run.triangle = CommessaConfig.default().triangles[i]
	AudioManager.music(&"")
	if change_scene_on_choice:
		SceneLoader.change_scene(Scenes.COMMESSA)


static func _date(seed_value: int) -> String:
	return "%02d/%02d" % [seed_value % 100, (seed_value / 100) % 100]
