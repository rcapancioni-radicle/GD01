extends Control
## Coin-op title screen: logo, hi score, the two partners as peers and the
## client; menu (play, commessa, daily challenge, how to play, high scores,
## options, quit). With no credits
## (and free play off) it shows INSERT COIN. Idle for a while -> attract mode
## (leaderboard -> how to play -> demo -> title).

const BLINK_TIME := 0.5
## Seconds between the bosses' idle "tell" animations (they alternate).
const TELL_INTERVAL := 3.0
const TELL_TIME := 1.0
const ATTRACT_AFTER := 20.0
enum Row { PLAY, COMMESSA, DAILY, HOW_TO, LEADERBOARD, OPTIONS, QUIT, CHALLENGE, QUICK }

## Disabled by tests, which must not replace the running scene.
@export var change_scene_on_start: bool = true

var _tell_turn: int = 0
var _idle: float = 0.0
var _menu: MenuList
## Row kind of each menu row (a colleague's challenge adds a row on top).
var _row_ids: Array[Row] = []
var _options: OptionsPanel

@onready var _hi_score: Label = %HiScore
@onready var _subtitle: Label = %Subtitle
@onready var _prompt: Label = %Prompt
@onready var _credits: Label = %Credits
@onready var _copyright: Label = %Copyright
@onready var _angelo: AnimatedSprite2D = %Angelo
@onready var _roberto: AnimatedSprite2D = %Roberto
@onready var _client: AnimatedSprite2D = %Client
@onready var _client_f: AnimatedSprite2D = %ClientF
@onready var _blink_timer: Timer = %BlinkTimer
@onready var _tell_timer: Timer = %TellTimer


func _ready() -> void:
	get_tree().paused = false
	GameManager.attract_mode = false
	for pair: Array in [[_angelo, &"angelo"], [_roberto, &"roberto"], [_client, &"client"], [_client_f, &"client_f"]]:
		var sprite: AnimatedSprite2D = pair[0]
		sprite.sprite_frames = SpriteSheets.get_frames(pair[1])
		sprite.play(&"idle")
	_menu = MenuList.new()
	_menu.position = Vector2(142, 100)
	_menu.add_theme_constant_override(&"separation", 3)
	add_child(_menu)
	var rows: Array[Callable] = []
	if not GameManager.pending_challenge.is_empty():
		_add_row(rows, Row.CHALLENGE, func() -> String:
			var ok: bool = GameManager.pending_challenge.get("mode", &"") == &"migration" or Share.is_current(GameManager.pending_challenge)
			return tr("MENU_CHALLENGE") if ok else tr("MENU_CHALLENGE_EXPIRED"))
	_add_row(rows, Row.QUICK, func() -> String: return tr("MENU_QUICK"))
	_add_row(rows, Row.PLAY, func() -> String: return tr("MENU_PLAY"))
	_add_row(rows, Row.COMMESSA, func() -> String: return tr("MENU_COMMESSA"))
	_add_row(rows, Row.DAILY, func() -> String: return tr("MENU_DAILY"))
	_add_row(rows, Row.HOW_TO, func() -> String: return tr("MENU_HOW_TO"))
	_add_row(rows, Row.LEADERBOARD, func() -> String: return tr("MENU_LEADERBOARD"))
	_add_row(rows, Row.OPTIONS, func() -> String: return tr("MENU_OPTIONS"))
	if not OS.has_feature("web"):
		_add_row(rows, Row.QUIT, func() -> String: return tr("MENU_QUIT"))
	_menu.set_rows(rows)
	_menu.chosen.connect(_on_chosen)
	_options = OptionsPanel.new()
	_options.visible = false
	_options.position = Vector2(56, 48)
	add_child(_options)
	_options.closed.connect(func() -> void:
		_menu.active = true
		_refresh_texts())
	_blink_timer.start(BLINK_TIME)
	_blink_timer.timeout.connect(func() -> void: _prompt.visible = not _prompt.visible)
	_tell_timer.start(TELL_INTERVAL)
	_tell_timer.timeout.connect(_on_tell_timeout)
	EventBus.credits_changed.connect(_refresh_prompt.unbind(1))
	_refresh_texts()
	AudioManager.music(&"title")


func _process(delta: float) -> void:
	_idle += delta
	if _idle >= ATTRACT_AFTER and change_scene_on_start and not _options.visible and not SceneLoader.is_busy():
		GameManager.attract_mode = true
		SceneLoader.change_scene(Scenes.LEADERBOARD)


func _input(event: InputEvent) -> void:
	if event.is_pressed():
		_idle = 0.0


func _unhandled_input(event: InputEvent) -> void:
	var tap: bool = event is InputEventMouseButton and event.pressed and not _menu.visible
	if event.is_action_pressed(&"insert_coin") or tap:
		GameManager.insert_coin()
		AudioManager.sfx(&"coin_insert")
		get_viewport().set_input_as_handled()


func _notification(what: int) -> void:
	if what == NOTIFICATION_TRANSLATION_CHANGED and is_node_ready():
		_refresh_texts()


func _add_row(rows: Array[Callable], id: Row, text: Callable) -> void:
	rows.append(text)
	_row_ids.append(id)


func menu() -> MenuList:
	return _menu


## GIOCA / COMMESSA / SFIDA DEL GIORNO: first choose the client (he or she),
## then the run starts.
func _try_start(start: Callable) -> void:
	if SceneLoader.is_busy() or not GameManager.can_start():
		AudioManager.sfx(&"denied")
		return
	_menu.active = false
	var select := CharacterSelect.new()
	add_child(select)
	select.chosen.connect(start)
	select.tree_exited.connect(func() -> void: _menu.active = true)


func _start_run(skin: StringName) -> void:
	if not GameManager.new_game():
		return
	(_client if skin == &"client" else _client_f).play(&"attack")
	AudioManager.music(&"")
	if change_scene_on_start:
		SceneLoader.change_scene(Scenes.LEVEL_1)


## COMMESSA mode: a new random commessa, today's challenge (same for everyone) or
## a colleague's challenge from a shared link (same commessa, a score to beat).
func _start_commessa(skin: StringName, daily: bool, challenge: Dictionary = {}) -> void:
	if not GameManager.new_game():
		return
	var seed_value := CommessaRun.daily_seed() if daily else randi()
	if not challenge.is_empty():
		seed_value = int(challenge["seed"])
	GameManager.commessa = CommessaRun.create(CommessaConfig.default(), seed_value, daily)
	if not challenge.is_empty():
		GameManager.commessa.challenge_score = maxi(int(challenge["score"]), 1)
		GameManager.pending_challenge = {}
	(_client if skin == &"client" else _client_f).play(&"attack")
	if change_scene_on_start:
		SceneLoader.change_scene(Scenes.COMMESSA_BRIEFING)


## MIGRAZIONE IN 90 SECONDI: one tap, no character choice (the client alternates).
func _start_quick(to_beat: int) -> void:
	if SceneLoader.is_busy() or not GameManager.new_game():
		AudioManager.sfx(&"denied")
		return
	GameManager.client_skin = CharacterSelect.SKINS[randi() % CharacterSelect.SKINS.size()]
	GameManager.migration_to_beat = to_beat
	AudioManager.music(&"")
	if change_scene_on_start:
		SceneLoader.change_scene(Scenes.MIGRATION)


func _on_chosen(row: int) -> void:
	match _row_ids[row]:
		Row.QUICK:
			_start_quick(0)
		Row.CHALLENGE:
			if GameManager.pending_challenge.get("mode", &"") == &"migration":
				var to_beat := maxi(int(GameManager.pending_challenge["score"]), 1)
				GameManager.pending_challenge = {}
				_start_quick(to_beat)
			elif Share.is_current(GameManager.pending_challenge):
				_try_start(_start_commessa.bind(false, GameManager.pending_challenge.duplicate()))
			else:
				# Made for older content: the same seed would build another commessa.
				GameManager.pending_challenge = {}
				_try_start(_start_commessa.bind(true))
		Row.PLAY:
			_try_start(_start_run)
		Row.COMMESSA:
			_try_start(_start_commessa.bind(false))
		Row.DAILY:
			_try_start(_start_commessa.bind(true))
		Row.HOW_TO:
			if change_scene_on_start:
				SceneLoader.change_scene(Scenes.HOW_TO_PLAY)
		Row.LEADERBOARD:
			if change_scene_on_start:
				GameManager.last_rank = -1
				SceneLoader.change_scene(Scenes.LEADERBOARD)
		Row.OPTIONS:
			_menu.active = false
			_options.open()
		Row.QUIT:
			get_tree().quit()


func _refresh_texts() -> void:
	_hi_score.text = tr("TITLE_HI_SCORE") % SaveManager.top_score()
	_subtitle.text = tr("TITLE_SUBTITLE")
	_copyright.text = tr("TITLE_COPYRIGHT") % GameManager.config.brand_site.to_upper()
	_menu.refresh()
	_refresh_prompt()


func _refresh_prompt() -> void:
	var free_play := GameManager.config.free_play
	var can_start := GameManager.can_start()
	# Without credits the menu gives way to the blinking INSERT COIN.
	_prompt.text = tr("TITLE_INSERT_COIN")
	_blink_timer.paused = can_start
	_prompt.visible = not can_start
	_menu.visible = can_start
	_menu.active = can_start and not _options.visible
	_credits.text = tr("TITLE_FREE_PLAY") if free_play else tr("TITLE_CREDIT") % GameManager.credits


## Angelo and Roberto take turns: same animation, same timing (they are peers).
func _on_tell_timeout() -> void:
	var sprite := _angelo if _tell_turn == 0 else _roberto
	_tell_turn = 1 - _tell_turn
	sprite.play(&"tell")
	# Bound method, not a lambda: if the title is freed first (START during the tell),
	# Godot drops the connection instead of calling into a freed sprite (crash in release).
	get_tree().create_timer(TELL_TIME).timeout.connect(sprite.play.bind(&"idle"))
