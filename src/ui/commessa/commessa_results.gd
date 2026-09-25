class_name CommessaResults
extends CanvasLayer
## "COMMESSA CONSEGNATA!": the phases' score, the triangle bonus, the total and
## the bests (ever and today's challenge). Any key (after a moment) or a timeout closes it.

signal closed

const MIN_SECONDS := 1.5
const MAX_SECONDS := 10.0

var _lines: Array[Array] = []
var _time: float = 0.0
var _done: bool = false


func _init() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS


func setup(run: CommessaRun, base: int, bonus: int, saved: Dictionary) -> void:
	var names: Array[String] = []
	for id in run.modules:
		var m := CommessaConfig.default().module(id)
		names.append(tr(m.name_key) if m else String(id).to_upper())
	var total := base + bonus
	_lines = [
		[tr(run.sector.name_key), Palette.STEEL],
		[tr(run.triangle.name_key) if run.triangle else "", Palette.STEEL],
		[tr("COMMESSA_MODULES") % (", ".join(names) if not names.is_empty() else "-"), Palette.STEEL],
		["", Color.WHITE],
		["%-16s %7d" % [tr("COMMESSA_RESULTS_SCORE"), base], Color.WHITE],
		["%-16s %7d" % [tr("COMMESSA_RESULTS_BONUS") % _mult(run), bonus], Palette.GOLD],
		["%-16s %7d" % [tr("COMMESSA_RESULTS_TOTAL"), total], Color.WHITE],
		["", Color.WHITE],
		["%-16s %7d" % [tr("COMMESSA_RESULTS_BEST"), int(saved.get("best", total))], Palette.CYAN],
	]
	if run.daily:
		_lines.append(["%-16s %7d" % [tr("COMMESSA_RESULTS_DAILY"), int(saved.get("daily_best", total))], Palette.CYAN])
	if saved.get("new_best", false) or saved.get("new_daily", false):
		_lines.append([tr("COMMESSA_NEW_RECORD"), Palette.GOLD])


static func _mult(run: CommessaRun) -> String:
	return "%.2f" % run.score_multiplier()


func _ready() -> void:
	UiKit.veil(self, 0.85)
	UiKit.label(self, tr("COMMESSA_RESULTS_TITLE"), Vector2(0, 20), Palette.RADICLE_RED, 16)
	for i in _lines.size():
		UiKit.label(self, _lines[i][0], Vector2(0, 52 + i * 12), _lines[i][1])
	UiKit.label(self, GameManager.brand_line(), Vector2(0, 204), Palette.STEEL)
	AudioManager.sfx(&"level_clear")


func _process(delta: float) -> void:
	_time += delta
	if _time >= MAX_SECONDS:
		close()


func _input(event: InputEvent) -> void:
	if _time >= MIN_SECONDS and event.is_pressed() and not event.is_echo() and not event is InputEventMouseMotion:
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
