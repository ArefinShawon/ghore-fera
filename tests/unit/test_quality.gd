extends GutTest


func test_every_preset_has_settings_and_name() -> void:
	for preset: int in Quality.Preset.values():
		assert_true(Quality.SETTINGS.has(preset), "settings for %d" % preset)
		assert_true(Quality.NAMES.has(preset), "name for %d" % preset)


func test_presets_scale_up() -> void:
	var low: Dictionary = Quality.SETTINGS[Quality.Preset.LOW]
	var bal: Dictionary = Quality.SETTINGS[Quality.Preset.BALANCED]
	var high: Dictionary = Quality.SETTINGS[Quality.Preset.HIGH]
	assert_lt(low["scale_3d"], bal["scale_3d"])
	assert_lt(bal["scale_3d"], high["scale_3d"])
	assert_false(low["shadows"])
	assert_true(bal["shadows"])
