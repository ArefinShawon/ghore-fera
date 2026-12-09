extends GutTest

const PATH := "user://test_settings.json"


func after_each() -> void:
	for p in [PATH, PATH + ".bak", PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func test_defaults() -> void:
	var s := GameSettings.load_from(PATH)
	assert_eq(s.language, "bn")
	assert_eq(s.quality, Quality.Preset.BALANCED)
	assert_true(s.haptics)
	assert_eq(s.text_scale, 1.0)


func test_round_trip() -> void:
	var s := GameSettings.new()
	s.language = "en"
	s.music_volume = 0.3
	s.quality = Quality.Preset.LOW
	s.haptics = false
	s.text_scale = 1.3
	assert_true(s.save_to(PATH))
	var back := GameSettings.load_from(PATH)
	assert_eq(back.language, "en")
	assert_almost_eq(back.music_volume, 0.3, 0.001)
	assert_eq(back.quality, Quality.Preset.LOW)
	assert_false(back.haptics)
	assert_eq(back.text_scale, 1.3)


func test_invalid_values_fall_back() -> void:
	var s := GameSettings.from_dict(
		{"language": "fr", "music_volume": 7.0, "quality": 42, "text_scale": 9.0}
	)
	assert_eq(s.language, "bn")
	assert_eq(s.music_volume, 1.0)
	assert_eq(s.quality, Quality.Preset.BALANCED)
	assert_eq(s.text_scale, 1.0)


func test_corrupt_file_gives_defaults() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string("[[[")
	f.close()
	var s := GameSettings.load_from(PATH)
	assert_eq(s.language, "bn")
	assert_true(FileAccess.file_exists(PATH + ".bak"))
