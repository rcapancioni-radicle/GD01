extends Control
## Coin-op title screen: logo, hi score, the two partners as peers and the client.
## INSERT COIN / START flow; free play is configured in game_config.tres.

## Until the first real level exists (M3), START opens the M1 test room.
const FIRST_SCENE := "res://src/level/sandbox/sandbox.tscn"
const BLINK_TIME := 0.5
## Seconds between the bosses' idle "tell" animations (they alternate).
const TELL_INTERVAL := 3.0
const TELL_TIME := 1.0

## Disabled by tests, which must not replace the running scene.
@export var change_scene_on_start: bool = true

var _tell_turn: int = 0

@onready var _hi_score: Label = %HiScore
@onready var _subtitle: Label = %Subtitle
@onready var _prompt: Label = %Prompt
@onready var _credits: Label = %Credits
@onready var _copyright: Label = %Copyright
@onready var _angelo: AnimatedSprite2D = %Angelo
@onready var _roberto: AnimatedSprite2D = %Roberto
@onready var _client: AnimatedSprite2D = %Client
@onready var _blink_timer: Timer = %BlinkTimer
@onready var _tell_timer: Timer = %TellTimer


func _ready() -> void:
	_hi_score.text = tr("TITLE_HI_SCORE") % SaveManager.top_score()
	_subtitle.text = tr("TITLE_SUBTITLE")
	_copyright.text = tr("TITLE_COPYRIGHT")
	for pair: Array in [[_angelo, &"angelo"], [_roberto, &"roberto"], [_client, &"client"]]:
		var sprite: AnimatedSprite2D = pair[0]
		sprite.sprite_frames = SpriteSheets.get_frames(pair[1])
		sprite.play(&"idle")
	_blink_timer.start(BLINK_TIME)
	_blink_timer.timeout.connect(func() -> void: _prompt.visible = not _prompt.visible)
	_tell_timer.start(TELL_INTERVAL)
	_tell_timer.timeout.connect(_on_tell_timeout)
	EventBus.credits_changed.connect(_refresh_prompt.unbind(1))
	_refresh_prompt()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"insert_coin"):
		GameManager.insert_coin()
	elif event.is_action_pressed(&"start"):
		_try_start()


func _try_start() -> void:
	if SceneLoader.is_busy() or not GameManager.new_game():
		return
	_client.play(&"attack")
	if change_scene_on_start:
		SceneLoader.change_scene(FIRST_SCENE)


func _refresh_prompt() -> void:
	var free_play := GameManager.config.free_play
	var can_start := GameManager.can_start()
	_prompt.text = tr("TITLE_PRESS_START") if can_start else tr("TITLE_INSERT_COIN")
	_credits.text = tr("TITLE_FREE_PLAY") if free_play else tr("TITLE_CREDIT") % GameManager.credits


## Angelo and Roberto take turns: same animation, same timing (they are peers).
func _on_tell_timeout() -> void:
	var sprite := _angelo if _tell_turn == 0 else _roberto
	_tell_turn = 1 - _tell_turn
	sprite.play(&"tell")
	get_tree().create_timer(TELL_TIME).timeout.connect(func() -> void: sprite.play(&"idle"))
