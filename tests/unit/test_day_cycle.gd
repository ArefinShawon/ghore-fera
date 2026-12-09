extends GutTest


func test_advance_covers_day_in_day_seconds() -> void:
	var h := DayCycle.advance(DayCycle.DAY_START, 600.0, 600.0)
	assert_almost_eq(h, DayCycle.DAY_END, 0.001)


func test_sun_highest_at_midday() -> void:
	var midday := (DayCycle.DAY_START + DayCycle.DAY_END) / 2.0
	assert_lt(DayCycle.sun_pitch(midday), DayCycle.sun_pitch(7.0))
	assert_lt(DayCycle.sun_pitch(midday), DayCycle.sun_pitch(18.5))
	assert_almost_eq(DayCycle.sun_pitch(midday), -62.0, 0.01)


func test_sample_hits_keyframes_exactly() -> void:
	var row := DayCycle.sample(12.0)
	assert_eq(row[0], DayCycle.KEYS[2][1])
	assert_almost_eq(row[1], DayCycle.KEYS[2][2], 0.0001)


func test_sample_interpolates_between_keys() -> void:
	var row := DayCycle.sample(10.0)
	assert_almost_eq(row[1], lerpf(DayCycle.KEYS[1][2], DayCycle.KEYS[2][2], 0.5), 0.0001)


func test_sample_clamps_outside_day() -> void:
	assert_eq(DayCycle.sample(3.0)[0], DayCycle.KEYS[0][1])
	assert_eq(DayCycle.sample(23.0)[0], DayCycle.KEYS[-1][1])


func test_period_keys() -> void:
	assert_eq(DayCycle.period_key(8.5), "TIME_MORNING")
	assert_eq(DayCycle.period_key(13.0), "TIME_NOON")
	assert_eq(DayCycle.period_key(16.0), "TIME_AFTERNOON")
	assert_eq(DayCycle.period_key(18.0), "TIME_EVENING")


func test_clock_is_twelve_hour() -> void:
	assert_eq(DayCycle.clock(8.5), "8:30")
	assert_eq(DayCycle.clock(12.25), "12:15")
	assert_eq(DayCycle.clock(18.0), "6:00")


func test_hold_at_dusk_waits_for_next_day() -> void:
	var d := DayCycle.new()
	d.hold_at_dusk = true
	d.hour = 18.99
	d.day_seconds = 1.0
	add_child_autofree(d)
	watch_signals(d)
	d._process(0.5)
	assert_signal_emit_count(d, "day_ended", 1)
	assert_eq(d.hour, DayCycle.DAY_END)
	assert_false(d.running)
	d._process(5.0)
	assert_signal_emit_count(d, "day_ended", 1)
	d.begin_next_day()
	assert_eq(d.hour, DayCycle.DAY_START)
	assert_true(d.running)
