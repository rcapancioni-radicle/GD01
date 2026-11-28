class_name CommessaResults
extends CanvasLayer
## "COMMESSA CONSEGNATA!": the project's goal, the phases' score, the triangle bonus,
## the total and the bests (ever, today's challenge, a colleague's score to beat).
## Any key (after a moment) or a timeout closes it. Where sharing exists (web) a
## menu takes its place: challenge a colleague, tell your manager, continue.

signal closed

const MIN_SECONDS := 1.5
const MAX_SECONDS := 10.0
## With the share menu there is no hurry (the web player chooses).
const MAX_SECONDS_SHARING := 60.0
enum Row { CHALLENGE, MANAGER, CONTINUE }

var _lines: Array[Array] = []
var _time: float = 0.0
var _done: bool = false
var _run: CommessaRun
var _total: int = 0
var _menu: MenuList
var _status: Label
## Sharing menu instead of "any key" (Share.enabled(); tests may force it).
var sharing: bool = Share.enabled()


func _init() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS


func setup(run: CommessaRun, base: int, bonus: int, saved: Dictionary, goal_bonus: int = 0) -> void:
	_run = run
	var names: Array[String] = []
	for id in run.modules:
		var m := CommessaConfig.default().module(id)
		names.append(tr(m.name_key) if m else String(id).to_upper())
	var total := base + bonus
	_total = total
	var heading := tr(run.sector.name_key)
	if run.project:
		heading = "%s - %s" % [tr(run.project.name_key), heading]
	_lines = [
		[heading, Palette.STEEL],
		[tr(run.triangle.name_key) if run.triangle else "", Palette.STEEL],
		[tr("COMMESSA_MODULES") % (", ".join(names) if not names.is_empty() else "-"), Palette.STEEL],
	]
	if run.project:
		_lines.append(["%-18s %7d" % [tr(run.project.result_key) % run.project.measure(run), goal_bonus], Palette.GOLD])
	_lines.append_array([
		["%-18s %7d" % [tr("COMMESSA_RESULTS_SCORE"), base], Color.WHITE],
		["%-18s %7d" % [tr("COMMESSA_RESULTS_BONUS") % _mult(run), bonus], Palette.GOLD],
		["%-18s %7d" % [tr("COMMESSA_RESULTS_TOTAL"), total], Color.WHITE],
		["%-18s %7d" % [tr("COMMESSA_RESULTS_BEST"), int(saved.get("best", total))], Palette.CYAN],
	])
	if run.daily:
		_lines.append(["%-18s %7d" % [tr("COMMESSA_RESULTS_DAILY"), int(saved.get("daily_best", total))], Palette.CYAN])
	if run.challenge_score > 0:
		var won := total >= run.challenge_score
		_lines.append([tr("COMMESSA_CHALLENGE_WON") if won else tr("COMMESSA_CHALLENGE_SHORT") % (run.challenge_score - total),
				Palette.GOLD if won else Palette.STEEL])
	if saved.get("new_best", false) or saved.get("new_daily", false):
		_lines.append([tr("COMMESSA_NEW_RECORD"), Palette.GOLD])


static func _mult(run: CommessaRun) -> String:
	return "%.2f" % run.score_multiplier()


func _ready() -> void:
	UiKit.veil(self, 0.85)
	UiKit.label(self, tr("COMMESSA_RESULTS_TITLE"), Vector2(0, 12), Palette.RADICLE_RED, 16)
	for i in _lines.size():
		UiKit.label(self, _lines[i][0], Vector2(0, 34 + i * 10), _lines[i][1])
	UiKit.label(self, GameManager.brand_line(), Vector2(0, 212), Palette.STEEL)
	if sharing:
		_menu = MenuList.new()
		_menu.position = Vector2(88, 162)
		_menu.add_theme_constant_override(&"separation", 2)
		_menu.visible = false
		add_child(_menu)
		var rows: Array[Callable] = [
			func() -> String: return tr("RESULTS_CHALLENGE"),
			func() -> String: return tr("RESULTS_MANAGER"),
			func() -> String: return tr("RESULTS_CONTINUE"),
		]
		_menu.set_rows(rows)
		_menu.chosen.connect(_on_row_chosen)
		_status = UiKit.label(self, "", Vector2(0, 150), Palette.CYAN)
		# The menu is tapped directly: the game's touch buttons would sit on it.
		for node in get_tree().get_nodes_in_group(&"touch_controls"):
			(node as CanvasLayer).visible = false
	AudioManager.sfx(&"level_clear")


func menu() -> MenuList:
	return _menu


func _process(delta: float) -> void:
	_time += delta
	if _menu and not _menu.visible and _time >= MIN_SECONDS:
		_menu.visible = true
	if _time >= (MAX_SECONDS_SHARING if sharing else MAX_SECONDS):
		close()


func _input(event: InputEvent) -> void:
	if sharing:
		if event.is_pressed():
			_time = MIN_SECONDS   # someone is choosing: the timeout waits
		return
	if _time >= MIN_SECONDS and event.is_pressed() and not event.is_echo() and not event is InputEventMouseMotion:
		close()


func _on_row_chosen(row: int) -> void:
	match row:
		Row.CHALLENGE:
			var sent := Share.send_challenge(_run, _total)
			_status.text = tr("SHARE_COPIED") if sent == Share.Sent.CLIPBOARD else tr("SHARE_OPENED")
		Row.MANAGER:
			var sent := Share.send_to_manager()
			_status.text = tr("SHARE_MAIL") if sent == Share.Sent.MAIL else tr("SHARE_OPENED")
		Row.CONTINUE:
			close()


func close() -> void:
	if _done:
		return
	_done = true
	closed.emit()


func text() -> String:
	var parts: Array[String] = []
	for line in _lines:
		parts.append(line[0])
	return "\n".join(parts)
