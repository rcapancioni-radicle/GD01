extends Node
## Music with cross-fade (two players) and a pool of SFX players.
## Buses are defined in res://default_bus_layout.tres (Master, Music, SFX).

const MUSIC_BUS := &"Music"
const SFX_BUS := &"SFX"
const SFX_POOL_SIZE := 12
const SILENT_DB := -60.0

var _music_players: Array[AudioStreamPlayer] = []
var _active_music: int = 0
var _music_tween: Tween
var _sfx_pool: Array[AudioStreamPlayer] = []


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		var player := AudioStreamPlayer.new()
		player.bus = MUSIC_BUS
		add_child(player)
		_music_players.append(player)
	for i in SFX_POOL_SIZE:
		var player := AudioStreamPlayer.new()
		player.bus = SFX_BUS
		add_child(player)
		_sfx_pool.append(player)
	set_bus_volume(MUSIC_BUS, SaveManager.get_setting("music_volume", 0.8))
	set_bus_volume(SFX_BUS, SaveManager.get_setting("sfx_volume", 1.0))


## Cross-fades to `stream`. Does nothing if it is already playing.
func play_music(stream: AudioStream, fade_time: float = 0.5) -> void:
	var current := _music_players[_active_music]
	if current.playing and current.stream == stream:
		return
	_active_music = 1 - _active_music
	var next := _music_players[_active_music]
	next.stream = stream
	next.volume_db = SILENT_DB
	next.play()
	_fade(current, next, fade_time)


func stop_music(fade_time: float = 0.5) -> void:
	_fade(_music_players[_active_music], null, fade_time)


## Plays a one-shot on a free pooled player (steals the oldest if all are busy).
func play_sfx(stream: AudioStream, pitch_variance: float = 0.0, volume_db: float = 0.0) -> void:
	if stream == null:
		return
	var player := _free_sfx_player()
	player.stream = stream
	player.volume_db = volume_db
	player.pitch_scale = 1.0 + randf_range(-pitch_variance, pitch_variance)
	player.play()


## Sets a bus volume from a linear 0..1 value.
func set_bus_volume(bus: StringName, linear: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index == -1:
		push_warning("AudioManager: unknown bus %s" % bus)
		return
	linear = clampf(linear, 0.0, 1.0)
	AudioServer.set_bus_volume_db(index, linear_to_db(linear) if linear > 0.0 else SILENT_DB)
	AudioServer.set_bus_mute(index, linear == 0.0)


func _free_sfx_player() -> AudioStreamPlayer:
	for player in _sfx_pool:
		if not player.playing:
			return player
	# All busy: recycle the first one and rotate it to the back.
	var oldest: AudioStreamPlayer = _sfx_pool.pop_front()
	_sfx_pool.append(oldest)
	return oldest


func _fade(out_player: AudioStreamPlayer, in_player: AudioStreamPlayer, duration: float) -> void:
	var stopping := out_player != null and out_player.playing
	if not stopping and in_player == null:
		return
	if _music_tween:
		_music_tween.kill()
	_music_tween = create_tween().set_parallel(true)
	if stopping:
		_music_tween.tween_property(out_player, "volume_db", SILENT_DB, duration)
	if in_player:
		_music_tween.tween_property(in_player, "volume_db", 0.0, duration)
	if stopping:
		_music_tween.chain().tween_callback(out_player.stop)
