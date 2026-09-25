extends GutTest
## Store purchases and their rules (GameManager).

var gm: Node


func _item(id: StringName) -> StoreItem:
	return load("res://src/data/store/%s.tres" % id) as StoreItem


func before_each() -> void:
	gm = load("res://src/autoload/game_manager.gd").new()
	gm.config = GameConfig.new()
	add_child_autofree(gm)


func test_all_store_items_load_with_translations() -> void:
	for id in StoreUI.ITEM_ORDER:
		var item := _item(id)
		assert_not_null(item, String(id))
		assert_ne(tr(item.name_key), item.name_key, "%s name" % id)
		assert_ne(tr(item.description_key), item.description_key, "%s description" % id)


func test_cannot_buy_without_budget() -> void:
	assert_false(gm.buy(_item(&"erp")))
	assert_false(gm.has_upgrade(&"erp"))


func test_buy_spends_budget_and_records_upgrade() -> void:
	watch_signals(EventBus)
	gm.add_budget(500)
	assert_true(gm.buy(_item(&"erp")))
	assert_eq(gm.budget, 500 - _item(&"erp").price)
	assert_true(gm.has_upgrade(&"erp"))
	assert_signal_emitted_with_parameters(EventBus, "upgrade_bought", [&"erp"])


func test_max_purchases() -> void:
	gm.add_budget(5000)
	var firewall := _item(&"firewall")
	assert_true(gm.buy(firewall))
	assert_true(gm.buy(firewall))
	assert_true(gm.is_sold_out(firewall))
	assert_false(gm.buy(firewall))
	assert_eq(gm.upgrade_count(&"firewall"), 2)


func test_backup_adds_a_life_and_upgrades_reset_with_the_run() -> void:
	gm.add_budget(1000)
	var lives: int = gm.lives
	gm.buy(_item(&"backup"))
	assert_eq(gm.lives, lives + 1)
	gm.continue_game()
	assert_true(gm.has_upgrade(&"backup"), "kept on continue")
	gm.reset_run()
	assert_false(gm.has_upgrade(&"backup"), "cleared on a new run")
