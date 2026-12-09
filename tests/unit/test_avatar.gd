extends GutTest
## Avatar picks the animation that fits the player's speed and always builds a figure.


func test_clip_follows_speed() -> void:
	assert_eq(Avatar.clip_for_speed(0.0), "Idle")
	assert_eq(Avatar.clip_for_speed(Player.WALK_SPEED), "Walk")
	assert_eq(Avatar.clip_for_speed(Player.RUN_SPEED), "Jog_Fwd")


func test_clip_rate_is_bounded() -> void:
	assert_almost_eq(Avatar.clip_rate(Player.WALK_SPEED), 1.0, 0.01)
	assert_almost_eq(Avatar.clip_rate(Player.RUN_SPEED), 1.0, 0.01)
	assert_lte(Avatar.clip_rate(0.3), 1.4)
	assert_gte(Avatar.clip_rate(0.3), 0.6)


func test_builds_both_genders_and_animates() -> void:
	for gender in ["boy", "girl"]:
		var a := Avatar.build(gender, Color.RED)
		assert_eq(a.name, "Model")
		add_child_autofree(a)
		assert_eq(a.current_clip(), "Idle", gender)
		a.set_speed(Player.RUN_SPEED)
		assert_eq(a.current_clip(), "Jog_Fwd", gender)


func test_unknown_gender_falls_back_to_placeholder() -> void:
	var a := Avatar.build("nobody", Color.RED)
	add_child_autofree(a)
	a.set_speed(2.0)
	assert_eq(a.current_clip(), "")
	assert_gt(a.get_child_count(), 0)
