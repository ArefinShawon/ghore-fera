extends GutTest


func test_center_is_zero() -> void:
	assert_eq(
		TouchJoystick.compute_output(Vector2(100, 100), Vector2(100, 100), 90.0, 0.12),
		Vector2.ZERO
	)


func test_inside_dead_zone_is_zero() -> void:
	assert_eq(TouchJoystick.compute_output(Vector2.ZERO, Vector2(5, 0), 90.0, 0.12), Vector2.ZERO)


func test_half_push_is_half() -> void:
	var out := TouchJoystick.compute_output(Vector2.ZERO, Vector2(45, 0), 90.0, 0.12)
	assert_almost_eq(out.x, 0.5, 0.001)
	assert_almost_eq(out.y, 0.0, 0.001)


func test_beyond_radius_clamps_to_one() -> void:
	var out := TouchJoystick.compute_output(Vector2.ZERO, Vector2(0, -400), 90.0, 0.12)
	assert_almost_eq(out.length(), 1.0, 0.001)
	assert_lt(out.y, 0.0)


func test_full_push_counts_as_run() -> void:
	var out := TouchJoystick.compute_output(Vector2.ZERO, Vector2(90, 0), 90.0, 0.12)
	assert_gt(out.length(), TouchJoystick.RUN_THRESHOLD)
