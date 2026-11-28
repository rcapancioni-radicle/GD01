extends GutTest
## Word of mouth: challenge links (same commessa, score to beat), the note for the
## manager, the kinds of project and their goals.

const CONFIG := preload("res://src/data/commessa/commessa_config.tres")


func test_challenge_link_round_trip() -> void:
	var url := Share.challenge_url(123456, 7890, "https://example.org/gioco/")
	assert_string_starts_with(url, "https://example.org/gioco/?sfida=123456&punti=7890")
	assert_string_contains(url, "utm_medium=sfida")
	var parsed := Share.parse_challenge(url.substr(url.find("?")))
	assert_eq(parsed, {"seed": 123456, "score": 7890, "version": CONFIG.challenge_version})
	assert_true(Share.is_current(parsed))


func test_bad_or_missing_challenges_are_ignored() -> void:
	assert_eq(Share.parse_challenge(""), {})
	assert_eq(Share.parse_challenge("?utm_source=x"), {})
	assert_eq(Share.parse_challenge("?sfida=abc&punti=10"), {})
	assert_eq(Share.parse_challenge("?sfida=-5&punti=oops"), {"seed": -5, "score": 0, "version": 0})
	assert_eq(Share.parse_challenge("?punti=-3&sfida=9&v=x"), {"seed": 9, "score": 0, "version": 0})


func test_links_from_older_content_are_expired() -> void:
	assert_false(Share.is_current(Share.parse_challenge("?sfida=9&punti=10")), "no version")
	assert_false(Share.is_current({"seed": 9, "score": 10, "version": CONFIG.challenge_version + 1}))


func test_content_changes_bump_the_challenge_version() -> void:
	assert_eq(CONFIG.content_fingerprint(), CONFIG.challenge_fingerprint,
			"COMMESSA content changed: shared challenge links would rebuild another commessa. " \
			+ "Bump challenge_version and set challenge_fingerprint in commessa_config.tres to %s" % CONFIG.content_fingerprint())


func test_challenge_text_names_the_project_and_score() -> void:
	var run := CommessaRun.create(CONFIG, 77, false)
	var text := Share.challenge_text(run, 4321)
	assert_string_contains(text, "4321")
	assert_string_contains(text, tr(run.project.name_key))
	assert_string_contains(text, tr(run.sector.name_key))


func test_manager_note_is_a_ready_email_with_the_contact_page() -> void:
	var mail := Share.manager_mailto()
	assert_string_starts_with(mail, "mailto:?subject=")
	assert_string_contains(mail, GameManager.config.manager_contact_url.uri_encode())
	assert_string_contains(GameManager.config.manager_contact_url, "utm_medium=manager")


func test_sharing_only_on_the_web_by_default() -> void:
	assert_false(GameManager.config.share_on_desktop)
	assert_eq(Share.enabled(), OS.has_feature("web"))


func test_every_project_comes_up_and_is_seeded() -> void:
	var seen := {}
	for seed_value in 60:
		var run := CommessaRun.create(CONFIG, seed_value, false)
		assert_eq(run.project, CommessaRun.create(CONFIG, seed_value, false).project, "same seed, same project")
		seen[run.project.id] = true
	assert_eq(seen.size(), CONFIG.projects.size())


func test_project_goals() -> void:
	GameManager.reset_run()
	var run := CommessaRun.create(CONFIG, 1, false)
	run.finish_phase(30, 0)
	run.finish_phase(12, 2)
	run.finish_phase(-4, 0)
	assert_eq(run.time_left_total, 42)
	assert_eq(run.clean_phases, 2)
	for p in CONFIG.projects:
		run.project = p
		match p.goal:
			CommessaProject.Goal.TIME_LEFT:
				assert_eq(run.project_bonus(), 42 * p.points_per_unit)
			CommessaProject.Goal.CLEAN_PHASES:
				assert_eq(run.project_bonus(), 2 * p.points_per_unit)
			CommessaProject.Goal.DATA_PERCENT:
				assert_eq(run.project_bonus(), GameManager.records_percent() * p.points_per_unit)
		assert_gt(p.points_per_unit, 0, "%s pays" % p.id)


func test_a_cloud_migration_starts_in_the_legacy_hall() -> void:
	var run := CommessaRun.create(CONFIG, 1, false)
	for p in CONFIG.projects:
		if p.id == &"cloud_migration":
			run.project = p
	assert_eq(run.phase_theme(), &"legacy", "ANALISI in the old system")
	run.phase = 1
	assert_eq(run.phase_theme(), run.sector.phase_themes[1], "then the client's own rooms")
