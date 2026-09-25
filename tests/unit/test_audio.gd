extends GutTest
## Audio assets referenced by id exist and load; music loops.


func test_every_sfx_id_has_a_file() -> void:
	for id in AudioManager.SFX_IDS:
		var stream := load(AudioManager.SFX_DIR + String(id) + ".wav") as AudioStream
		assert_not_null(stream, "sfx %s" % id)


func test_music_files_exist_and_loop() -> void:
	for id: StringName in AudioManager.MUSIC_FILES:
		var stream := load(AudioManager.MUSIC_DIR + AudioManager.MUSIC_FILES[id]) as AudioStreamWAV
		assert_not_null(stream, "music %s" % id)
		if stream:
			assert_eq(stream.loop_mode, AudioStreamWAV.LOOP_FORWARD, "%s loops" % id)


func test_playing_does_not_error() -> void:
	AudioManager.sfx(&"coin")
	AudioManager.music(&"title", 0.01)
	assert_eq(AudioManager.current_music, &"title")
	AudioManager.music(&"")
	assert_eq(AudioManager.current_music, &"")
