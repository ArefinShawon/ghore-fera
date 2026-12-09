extends GutTest


func test_nothing_active_until_assigned() -> void:
	var b := ChoreBook.new()
	assert_false(b.is_active("feed_chickens"))
	assert_eq(b.complete("feed_chickens"), 0)
	b.assign()
	assert_true(b.is_active("feed_chickens"))


func test_complete_pays_once() -> void:
	var b := ChoreBook.new()
	b.assign()
	assert_eq(b.complete("catch_fish"), 15)
	assert_eq(b.complete("catch_fish"), 0)
	assert_true(b.is_done("catch_fish"))
	assert_false(b.is_active("catch_fish"))


func test_unknown_chore_is_ignored() -> void:
	var b := ChoreBook.new()
	b.assign()
	assert_eq(b.complete("milk_the_tiger"), 0)


func test_all_done() -> void:
	var b := ChoreBook.new()
	b.assign()
	for id in ChoreBook.ids():
		assert_false(b.all_done())
		b.complete(id)
	assert_true(b.all_done())


func test_new_day_resets() -> void:
	var b := ChoreBook.new()
	b.assign()
	b.complete("water_plants")
	b.start_day(2)
	assert_false(b.assigned)
	assert_false(b.is_done("water_plants"))
	assert_eq(b.day, 2)


func test_same_day_keeps_progress() -> void:
	var b := ChoreBook.new()
	b.assign()
	b.complete("water_plants")
	b.start_day(1)
	assert_true(b.is_done("water_plants"))


func test_round_trip_through_save() -> void:
	var b := ChoreBook.new()
	b.start_day(4)
	b.assign()
	b.complete("feed_chickens")
	var s := SaveData.new()
	s.chores = b.to_dict()
	var back := ChoreBook.from_dict(SaveData.from_dict(s.to_dict()).chores)
	assert_eq(back.day, 4)
	assert_true(back.assigned)
	assert_true(back.is_done("feed_chickens"))
	assert_false(back.is_done("catch_fish"))


func test_from_dict_ignores_junk() -> void:
	var b := ChoreBook.from_dict({"day": -3, "done": "nope", "assigned": 1})
	assert_eq(b.day, 1)
	assert_true(b.done.is_empty())
	var c := ChoreBook.from_dict({"done": {"ghost": true, "catch_fish": true}})
	assert_eq(c.done.keys(), ["catch_fish"])


func test_signals() -> void:
	var b := ChoreBook.new()
	watch_signals(b)
	b.assign()
	b.complete("feed_chickens")
	assert_signal_emitted_with_parameters(b, "completed", ["feed_chickens", 10])
	assert_signal_emit_count(b, "changed", 2)
