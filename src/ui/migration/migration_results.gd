class_name MigrationResults
extends CanvasLayer
## End of MIGRAZIONE IN 90 SECONDI: a concrete outcome (data migrated, time, restore
## verified), the score against the best and a colleague's challenge, what Radicle
## does in one line, and the ways on: challenge a colleague, tell your manager (web),
## play the full story, continue. The contact QR sits beside them.

signal closed(next_scene: String)

enum Row { CHALLENGE, MANAGER, STORY, CONTINUE }

var _lines: Array[Array] = []
var _outcome: Dictionary = {}
var _rows: Array[Row] = []
var _menu: MenuList
var _status: Label
var _qr: TextureRect
var _done: bool = false
## Sharing rows (Share.enabled(); tests may force them).
var sharing: bool = Share.enabled()


func _init() -> void:
	layer = 25
	process_mode = Node.PROCESS_MODE_ALWAYS


func setup(outcome: Dictionary) -> void:
	_outcome = outcome
	var score := int(outcome["score"])
	_lines = [
		["%-20s %5d%%" % [tr("MIGRATION_DATA"), int(outcome["data"])], Color.WHITE],
		["%-20s %4d s" % [tr("MIGRATION_TIME"), int(outcome["seconds"])], Color.WHITE],
		[tr("MIGRATION_RESTORE") if outcome["verified"] else tr("MIGRATION_NO_RESTORE"),
				Palette.GOLD if outcome["verified"] else Palette.STEEL],
		["%-20s %6d" % [tr("MIGRATION_SCORE"), score], Color.WHITE],
		["%-20s %6d" % [tr("MIGRATION_BEST"), int(outcome.get("best", score))], Palette.CYAN],
	]
	var to_beat := int(outcome.get("to_beat", 0))
	if to_beat > 0:
		_lines.append([tr("COMMESSA_CHALLENGE_WON") if score >= to_beat else tr("COMMESSA_CHALLENGE_SHORT") % (to_beat - score),
				Palette.GOLD if score >= to_beat else Palette.STEEL])
	elif outcome.get("new_best", false):
		_lines.append([tr("COMMESSA_NEW_RECORD"), Palette.GOLD])


func _ready() -> void:
	UiKit.veil(self, 0.88)
	UiKit.label(self, tr("MIGRATION_TITLE"), Vector2(0, 10), Palette.RADICLE_RED, 16)
	for i in _lines.size():
		UiKit.label(self, _lines[i][0], Vector2(0, 34 + i * 11), _lines[i][1])
	UiKit.label(self, tr("MIGRATION_PITCH"), Vector2(0, 108), Palette.GOLD)
	_menu = MenuList.new()
	_menu.position = Vector2(24, 136)
	_menu.add_theme_constant_override(&"separation", 2)
	add_child(_menu)
	var rows: Array[Callable] = []
	if sharing:
		_add(rows, Row.CHALLENGE, "RESULTS_CHALLENGE")
		_add(rows, Row.MANAGER, "RESULTS_MANAGER")
	_add(rows, Row.STORY, "RESULTS_STORY")
	_add(rows, Row.CONTINUE, "RESULTS_CONTINUE")
	_menu.set_rows(rows)
	_menu.chosen.connect(_on_row_chosen)
	_status = UiKit.label(self, "", Vector2(24, 196), Palette.CYAN, 8, false)
	_qr = UiKit.contact_qr(self, Vector2(304, 140))
	UiKit.label(self, GameManager.brand_line(), Vector2(0, 214), Palette.STEEL)
	for node in get_tree().get_nodes_in_group(&"touch_controls"):
		(node as CanvasLayer).visible = false
	AudioManager.sfx(&"level_clear")


func _add(rows: Array[Callable], row: Row, key: String) -> void:
	rows.append(func() -> String: return tr(key))
	_rows.append(row)


func menu() -> MenuList:
	return _menu


func text() -> String:
	var parts: Array[String] = []
	for line in _lines:
		parts.append(line[0])
	return "\n".join(parts)


func _on_row_chosen(index: int) -> void:
	match _rows[index]:
		Row.CHALLENGE:
			var sent := Share.send_migration(int(_outcome["data"]), int(_outcome["seconds"]), int(_outcome["score"]))
			_status.text = tr("SHARE_COPIED") if sent == Share.Sent.CLIPBOARD else tr("SHARE_OPENED")
		Row.MANAGER:
			var sent := Share.send_to_manager()
			_status.text = tr("SHARE_MAIL") if sent == Share.Sent.MAIL else tr("SHARE_OPENED")
		Row.STORY:
			Metrics.event(&"story_from_quick")
			GameManager.new_game()
			close(Scenes.LEVEL_1)
		Row.CONTINUE:
			close("")


func close(next_scene: String) -> void:
	if _done:
		return
	_done = true
	closed.emit(next_scene)
