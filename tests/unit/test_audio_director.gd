extends GutTest

const LOOPS := ["music_morning", "music_evening", "amb_day", "amb_evening"]


func test_music_follows_the_hour() -> void:
	assert_eq(AudioDirector.music_for(6.0), "morning")
	assert_eq(AudioDirector.music_for(12.0), "morning")
	assert_eq(AudioDirector.music_for(16.5), "evening")
	assert_eq(AudioDirector.music_for(18.9), "evening")


func test_ambience_follows_the_hour() -> void:
	assert_eq(AudioDirector.ambience_for(9.0), "day")
	assert_eq(AudioDirector.ambience_for(17.5), "evening")


func test_step_weight_takes_crossfade_seconds_for_full_swing() -> void:
	var w := 0.0
	for i in 40:
		w = AudioDirector.step_weight(w, 1.0, 0.1, 4.0)
	assert_almost_eq(w, 1.0, 0.0001)
	assert_almost_eq(AudioDirector.step_weight(0.0, 1.0, 1.0, 4.0), 0.25, 0.0001)
	assert_almost_eq(AudioDirector.step_weight(1.0, 0.0, 1.0, 4.0), 0.75, 0.0001)


func test_silent_until_first_input() -> void:
	var audio := _director(9.0)
	assert_false(audio.started)
	for p in audio.find_children("*", "AudioStreamPlayer", false, false):
		assert_false((p as AudioStreamPlayer).playing)
	var tap := InputEventScreenTouch.new()
	tap.pressed = true
	audio._input(tap)
	assert_true(audio.started)
	assert_true(audio.music_player("morning").playing)


func test_crossfades_after_day_wraps_to_morning() -> void:
	var audio := _director(18.5)
	audio.start()
	for i in 50:
		audio._process(0.1)
	assert_almost_eq(audio.weight_of(audio.music_player("evening")), 1.0, 0.001)
	audio.day.hour = 6.0  # what DayCycle does at 19:00
	audio._process(2.0)
	assert_almost_eq(audio.weight_of(audio.music_player("evening")), 0.5, 0.001)
	assert_almost_eq(audio.weight_of(audio.music_player("morning")), 0.5, 0.001)
	audio._process(2.0)
	assert_almost_eq(audio.weight_of(audio.music_player("morning")), 1.0, 0.001)


func test_loop_assets_import_looping() -> void:
	for name in LOOPS:
		var s: AudioStreamWAV = load("res://assets/audio/%s.wav" % name)
		assert_ne(s.loop_mode, AudioStreamWAV.LOOP_DISABLED, name)


func _director(hour: float) -> AudioDirector:
	var day := DayCycle.new()
	day.running = false
	day.hour = hour
	add_child_autofree(day)
	var audio := AudioDirector.new()
	audio.day = day
	add_child_autofree(audio)
	return audio
