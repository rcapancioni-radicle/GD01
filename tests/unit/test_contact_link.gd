extends GutTest
## The contact QR / link to Radicle's contact page (finale and leaderboard).

var _was_on: bool


func before_each() -> void:
	_was_on = GameManager.config.contact_link_on_desktop


func after_each() -> void:
	GameManager.config.contact_link_on_desktop = _was_on


func _click(at: Vector2) -> InputEventMouseButton:
	var click := InputEventMouseButton.new()
	click.button_index = MOUSE_BUTTON_LEFT
	click.pressed = true
	click.position = at
	return click


func test_link_points_to_the_contact_page_with_tracking() -> void:
	var url := GameManager.config.contact_url
	assert_true(url.begins_with("https://radicle.it/contatti/"))
	assert_string_contains(url, "utm_source=gioco")
	assert_string_contains(url, "utm_medium=link", "told apart from the QR scans (utm_medium=qr)")


func test_desktop_build_keeps_the_player_in_the_game() -> void:
	GameManager.config.contact_link_on_desktop = false
	assert_eq(UiKit.contact_link_enabled(), OS.has_feature("web"))


func test_clicks_on_the_qr_open_the_link_instead_of_leaving() -> void:
	GameManager.config.contact_link_on_desktop = true
	var screen: Control = autofree(Control.new())
	add_child(screen)
	var qr := UiKit.contact_qr(screen, Vector2(100, 100))
	var size := UiKit.contact_qr_size()
	assert_eq(qr.mouse_filter, Control.MOUSE_FILTER_STOP, "clickable")
	assert_true(UiKit.is_contact_click(_click(Vector2(100, 100) + size * 0.5), qr), "on the QR")
	assert_true(UiKit.is_contact_click(_click(Vector2(100 + size.x * 0.5, 95)), qr), "on PARLIAMONE")
	assert_false(UiKit.is_contact_click(_click(Vector2(20, 20)), qr), "elsewhere: the screen may leave")
	var key := InputEventKey.new()
	key.pressed = true
	assert_false(UiKit.is_contact_click(key, qr), "keys still leave")
