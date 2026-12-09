extends GutTest

const PATH := "user://test_save.json"


func after_each() -> void:
	for p in [PATH, PATH + ".bak", PATH + ".tmp"]:
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


func test_missing_file_gives_defaults() -> void:
	var s := SaveData.load_from(PATH)
	assert_false(s.has_player)
	assert_eq(s.gender, "girl")
	assert_eq(s.day, 1)


func test_round_trip() -> void:
	var s := SaveData.new()
	s.has_player = true
	s.gender = "boy"
	s.player_name = "রাফি"
	s.outfit = 2
	s.coins = 120
	assert_true(s.save_to(PATH))
	var back := SaveData.load_from(PATH)
	assert_true(back.has_player)
	assert_eq(back.gender, "boy")
	assert_eq(back.player_name, "রাফি")
	assert_eq(back.outfit, 2)
	assert_eq(back.coins, 120)


func test_corrupt_file_gives_defaults_and_backup() -> void:
	var f := FileAccess.open(PATH, FileAccess.WRITE)
	f.store_string("{not json")
	f.close()
	var s := SaveData.load_from(PATH)
	assert_false(s.has_player)
	assert_true(FileAccess.file_exists(PATH + ".bak"), "corrupt file kept as .bak")


func test_unversioned_save_is_migrated() -> void:
	var migrated := SaveData.migrate({"has_player": true, "name": "Mitu"})
	assert_eq(migrated["version"], 1)
	assert_eq(migrated["player_name"], "Mitu")


func test_bad_values_are_cleaned() -> void:
	var s := SaveData.from_dict(
		{
			"gender": "dragon",
			"outfit": 99,
			"coins": -5,
			"day": 0,
			"player_name": "   abcdefghijklmnopqrstuvwxyz  "
		}
	)
	assert_eq(s.gender, "girl")
	assert_eq(s.outfit, SaveData.OUTFITS["girl"].size() - 1)
	assert_eq(s.coins, 0)
	assert_eq(s.day, 1)
	assert_eq(s.player_name.length(), SaveData.MAX_NAME_LENGTH)
