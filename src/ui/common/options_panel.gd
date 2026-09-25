class_name OptionsPanel
extends PanelContainer
## Settings: music and sfx volume, language, fullscreen. Changes apply and
## are saved immediately. Emits `closed` on BACK / cancel.

signal closed

const STEPS := 10

var _menu: MenuList
var _title: Label


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.063, 0.078, 0.122, 0.96)
	style.border_color = Color("#AF2318")
	style.set_border_width_all(1)
	style.set_content_margin_all(10)
	add_theme_stylebox_override(&"panel", style)
	var box := VBoxContainer.new()
	box.add_theme_constant_override(&"separation", 8)
	add_child(box)
	_title = Label.new()
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_title.add_theme_color_override(&"font_color", Color("#AF2318"))
	box.add_child(_title)
	_menu = MenuList.new()
	_menu.add_theme_constant_override(&"separation", 4)
	box.add_child(_menu)
	_menu.set_rows([
		func() -> String: return tr("OPT_MUSIC") % _volume_steps("music_volume"),
		func() -> String: return tr("OPT_SFX") % _volume_steps("sfx_volume"),
		func() -> String: return tr("OPT_LANGUAGE") % tr("OPT_LANGUAGE_NAME"),
		func() -> String: return tr("OPT_FULLSCREEN") % tr("OPT_ON" if SaveManager.get_setting("fullscreen", false) else "OPT_OFF"),
		func() -> String: return tr("MENU_BACK"),
	] as Array[Callable])
	_menu.adjusted.connect(_on_adjusted)
	_menu.chosen.connect(_on_chosen)
	_menu.cancelled.connect(_close)
	_title.text = tr("OPT_TITLE")


func open() -> void:
	visible = true
	_menu.active = true
	_menu.index = 0
	_menu.refresh()


func menu() -> MenuList:
	return _menu


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and _menu:
		_title.text = tr("OPT_TITLE")
		_menu.refresh()


func _volume_steps(key: String) -> int:
	return roundi(float(SaveManager.get_setting(key, 1.0)) * STEPS)


func _set_volume(key: String, bus: StringName, direction: int) -> void:
	var steps := clampi(_volume_steps(key) + direction, 0, STEPS)
	SaveManager.set_setting(key, steps / float(STEPS))
	AudioManager.set_bus_volume(bus, steps / float(STEPS))


func _on_adjusted(row: int, direction: int) -> void:
	match row:
		0:
			_set_volume("music_volume", AudioManager.MUSIC_BUS, direction)
		1:
			_set_volume("sfx_volume", AudioManager.SFX_BUS, direction)
		2:
			_toggle_language()
		3:
			_toggle_fullscreen()
	SaveManager.save_game()
	_menu.refresh()


func _on_chosen(row: int) -> void:
	match row:
		2:
			_on_adjusted(2, 1)
		3:
			_on_adjusted(3, 1)
		4:
			_close()


func _toggle_language() -> void:
	var next := "en" if SaveManager.get_setting("locale", "it") == "it" else "it"
	SaveManager.set_setting("locale", next)
	SaveManager.apply_settings()


func _toggle_fullscreen() -> void:
	SaveManager.set_setting("fullscreen", not SaveManager.get_setting("fullscreen", false))
	SaveManager.apply_settings()


func _close() -> void:
	visible = false
	_menu.active = false
	closed.emit()
