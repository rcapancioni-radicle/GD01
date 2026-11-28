extends Node
## Owns the state of the current run: score, budget, lives (backups),
## collected records and defeated bosses. Emits changes through EventBus.

const CONFIG_PATH := "res://src/data/game_config.tres"
const TOUCH_ASSIST_PATH := "res://src/data/touch_assist.tres"

var config: GameConfig
## Help for touchscreen play (see TouchAssist), used while touch_mode is on.
var touch_assist: TouchAssist
## The touch controls are shown: set at the start of a run and when the option changes.
var touch_mode: bool = false
## Coin-op credits; they survive between runs (the cabinet keeps them).
var credits: int = 0
## Sprite sheet of the protagonist: &"client" or &"client_f" (chosen before a run).
var client_skin: StringName = &"client"
var score: int = 0
var budget: int = 0
var lives: int = 0
var records_collected: int = 0
var records_total: int = 0
## Records of the levels already left (the data % of the finale covers the whole run).
var banked_records_collected: int = 0
var banked_records_total: int = 0
## Access badges (keys) carried in this run.
var badges: int = 0
## Silicon Valley icons freed in this run.
var icons_freed: int = 0
## Combo: hits in a row without being hit; raises the score multiplier.
var combo_hits: int = 0
var _combo_left: float = 0.0
## Store upgrades bought in this run: id -> count (kept on continue).
var upgrades: Dictionary[StringName, int] = {}
## Game flow between scenes: score waiting for initials, rank to highlight.
var pending_score: int = 0
var last_rank: int = -1
## True while the title/leaderboard/demo loop is running unattended.
var attract_mode: bool = false
var defeated_bosses: Array[StringName] = []
## The COMMESSA mode run in progress (null in the arcade story).
var commessa: CommessaRun = null
## A colleague's challenge from the web page address ({"seed", "score"}), offered
## on the title until it is played.
var pending_challenge: Dictionary = {}
## Score to beat in the quick migration (a colleague's link; 0 = none).
var migration_to_beat: int = 0


## "SOFTWARE GESTIONALI - RADICLE.IT": claim and website for on-screen credits.
func brand_line() -> String:
	return "%s - %s" % [config.brand_claim.to_upper(), config.brand_site.to_upper()]


func _exit_tree() -> void:
	# Static caches outlive scenes: release them so the engine exits cleanly.
	SpriteSheets.clear_cache()
	Lights.clear_cache()


func _ready() -> void:
	if config == null:
		config = load(CONFIG_PATH) as GameConfig
	if touch_assist == null:
		touch_assist = load(TOUCH_ASSIST_PATH) as TouchAssist
	pending_challenge = Share.challenge_from_page()
	reset_run()


# --- Cabinet (credits) ---

func insert_coin() -> void:
	credits = mini(credits + 1, config.max_credits)
	EventBus.credits_changed.emit(credits)


func can_start() -> bool:
	return config.free_play or credits > 0


## Starts a fresh run from the title screen, consuming a credit unless free play.
## Returns false if there are no credits.
func new_game() -> bool:
	if not can_start():
		return false
	if not config.free_play:
		credits -= 1
		EventBus.credits_changed.emit(credits)
	reset_run()
	EventBus.game_started.emit()
	return true


func reset_run() -> void:
	touch_mode = TouchControls.should_show()
	score = 0
	budget = config.starting_budget
	lives = config.starting_lives
	records_collected = 0
	records_total = 0
	banked_records_collected = 0
	banked_records_total = 0
	badges = 0
	icons_freed = 0
	upgrades.clear()
	break_combo()
	defeated_bosses.clear()
	commessa = null
	_emit_all()


# --- Score ---

func _process(delta: float) -> void:
	if _combo_left > 0.0:
		_combo_left -= delta
		if _combo_left <= 0.0:
			break_combo()


## A hit landed on a manager or a partner: the combo grows.
func register_hit() -> void:
	combo_hits += 1
	_combo_left = config.combo_window
	EventBus.combo_changed.emit(combo_hits, combo_multiplier())


## The client was hit (or the window expired): back to x1.
func break_combo() -> void:
	if combo_hits == 0:
		return
	combo_hits = 0
	_combo_left = 0.0
	EventBus.combo_changed.emit(0, 1)


func combo_multiplier() -> int:
	return mini(1 + combo_hits / config.combo_step, config.combo_max_multiplier)


## Adds points multiplied by the combo. Returns the points actually gained.
func add_combo_score(points: int) -> int:
	var gained := points * combo_multiplier()
	add_score(gained)
	return gained

func add_score(points: int) -> void:
	if points <= 0:
		return
	score = mini(score + points, config.max_score)
	EventBus.score_changed.emit(score)


# --- Budget ---

func add_budget(amount: int) -> void:
	if amount <= 0:
		return
	if commessa and commessa.triangle:
		amount = maxi(1, roundi(amount * commessa.triangle.budget_multiplier))
	budget = mini(budget + amount, config.max_budget)
	EventBus.budget_changed.emit(budget)


## Spends budget in the shop. Returns false (and spends nothing) if not enough.
func spend_budget(amount: int) -> bool:
	if amount < 0 or amount > budget:
		return false
	budget -= amount
	EventBus.budget_changed.emit(budget)
	return true


## Takes budget away (e.g. Roberto's handshake). Returns the amount actually lost.
func lose_budget(amount: int) -> int:
	var lost: int = clampi(amount, 0, budget)
	if lost > 0:
		budget -= lost
		EventBus.budget_changed.emit(budget)
	return lost


# --- Lives (Radicle Backup) ---

func add_life() -> void:
	lives += 1
	EventBus.lives_changed.emit(lives)


## Consumes a life. Returns true when the run is over (no lives left).
func lose_life() -> bool:
	lives = maxi(lives - 1, 0)
	EventBus.lives_changed.emit(lives)
	if lives == 0:
		EventBus.game_over.emit()
		return true
	return false


## Coin-op continue: score is reset, lives restored, progress and budget kept.
func continue_game() -> void:
	score = 0
	lives = config.starting_lives
	EventBus.score_changed.emit(score)
	EventBus.lives_changed.emit(lives)
	EventBus.game_continued.emit()


# --- Badges (keys for locked cabinets) ---

func add_badge() -> void:
	badges += 1
	EventBus.badges_changed.emit(badges)


## Consumes a badge. Returns false if the client has none.
func use_badge() -> bool:
	if badges <= 0:
		return false
	badges -= 1
	EventBus.badges_changed.emit(badges)
	return true


# --- Store upgrades ---

func upgrade_count(id: StringName) -> int:
	return upgrades.get(id, 0)


func has_upgrade(id: StringName) -> bool:
	return upgrade_count(id) > 0


func can_buy(item: StoreItem) -> bool:
	return not is_sold_out(item) and budget >= item.price


func is_sold_out(item: StoreItem) -> bool:
	return item.max_purchases > 0 and upgrade_count(item.id) >= item.max_purchases


## Spends the budget and records the purchase. Instant effects (backup) apply
## here; effects on the client and the level are applied by whoever listens to
## EventBus.upgrade_bought (Player, Level).
func buy(item: StoreItem) -> bool:
	if not can_buy(item):
		return false
	spend_budget(item.price)
	upgrades[item.id] = upgrade_count(item.id) + 1
	if item.id == &"backup":
		add_life()
	EventBus.upgrade_bought.emit(item.id)
	return true


## Adds an upgrade without paying (COMMESSA modules, boss rewards).
func grant_upgrade(id: StringName) -> void:
	upgrades[id] = upgrade_count(id) + 1
	if id == &"backup":
		add_life()
	EventBus.upgrade_bought.emit(id)


## Extra energy for the managers (COMMESSA triangle: quality sacrificed).
func enemy_health_bonus() -> int:
	return commessa.triangle.enemy_health_bonus if commessa and commessa.triangle else 0


# --- Records (data collected for the Database) ---

func set_records_total(total: int) -> void:
	records_total = maxi(total, 0)
	records_collected = mini(records_collected, records_total)
	EventBus.records_changed.emit(records_collected, records_total)


func collect_record() -> void:
	if records_collected >= records_total:
		return
	records_collected += 1
	EventBus.records_changed.emit(records_collected, records_total)


## Percentage of data migrated in the whole run so far, 0..100.
func records_percent() -> int:
	var total := banked_records_total + records_total
	if total == 0:
		return 0
	return roundi(100.0 * (banked_records_collected + records_collected) / total)


## Called when leaving a level: its records move to the run totals.
func bank_records() -> void:
	banked_records_collected += records_collected
	banked_records_total += records_total
	records_collected = 0
	records_total = 0
	EventBus.records_changed.emit(records_collected, records_total)


# --- Bosses (peers, player-chosen order) ---

## Cross rewards (Mega Man style): each victory helps against the other partner.
const BOSS_REWARDS := {&"angelo": &"db", &"roberto": &"contract"}


func defeat_boss(boss_id: StringName) -> void:
	if boss_id not in config.boss_ids or boss_id in defeated_bosses:
		return
	defeated_bosses.append(boss_id)
	var reward: StringName = BOSS_REWARDS.get(boss_id, &"")
	if reward != &"" and not has_upgrade(reward):
		upgrades[reward] = 1
		EventBus.upgrade_bought.emit(reward)
	EventBus.boss_defeated.emit(boss_id)
	if are_all_bosses_defeated():
		EventBus.all_bosses_defeated.emit()


func is_boss_defeated(boss_id: StringName) -> bool:
	return boss_id in defeated_bosses


func are_all_bosses_defeated() -> bool:
	for id in config.boss_ids:
		if id not in defeated_bosses:
			return false
	return true


## Attack speed multiplier for a boss. Whoever is fought after the other
## gets the same bonus, so neither boss is "the final one".
func boss_speed_multiplier(boss_id: StringName) -> float:
	for id in defeated_bosses:
		if id != boss_id:
			return 1.0 + config.second_boss_speed_bonus
	return 1.0


func _emit_all() -> void:
	EventBus.score_changed.emit(score)
	EventBus.budget_changed.emit(budget)
	EventBus.lives_changed.emit(lives)
	EventBus.records_changed.emit(records_collected, records_total)
	EventBus.badges_changed.emit(badges)


# --- Touch assist ---

## Time scale of enemy and boss projectiles (slower on touch, same paths).
func enemy_projectile_time_scale() -> float:
	return touch_assist.enemy_projectile_speed if touch_mode else 1.0


## Parry window and the pause it needs before the swing: easier on touch.
func parry_window(stats: PlayerStats) -> float:
	return touch_assist.parry_window if touch_mode else stats.parry_window


func parry_rest(stats: PlayerStats) -> float:
	return touch_assist.parry_rest if touch_mode else stats.parry_rest


## Business cards steer toward managers (Radicle CRM, or always on touch).
func homing_cards() -> bool:
	return has_upgrade(&"crm") or (touch_mode and touch_assist.homing_cards)
