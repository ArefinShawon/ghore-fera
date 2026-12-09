extends GutTest

const FORWARD := Vector3(0, 0, 1)


func test_no_candidates() -> void:
	assert_eq(Interactor.pick_best(Vector3.ZERO, FORWARD, []), -1)


func test_nearest_wins_when_both_in_front() -> void:
	var c := [{"pos": Vector3(0, 0, 1.6)}, {"pos": Vector3(0, 0, 0.8)}]
	assert_eq(Interactor.pick_best(Vector3.ZERO, FORWARD, c), 1)


func test_front_beats_slightly_nearer_behind() -> void:
	var c := [{"pos": Vector3(0, 0, -1.0)}, {"pos": Vector3(0, 0, 1.3)}]
	assert_eq(Interactor.pick_best(Vector3.ZERO, FORWARD, c), 1)


func test_priority_breaks_ties() -> void:
	var c := [
		{"pos": Vector3(1, 0, 1), "priority": 0.0}, {"pos": Vector3(-1, 0, 1), "priority": 0.5}
	]
	assert_eq(Interactor.pick_best(Vector3.ZERO, FORWARD, c), 1)


func test_height_is_ignored() -> void:
	var c := [{"pos": Vector3(0, 3, 1.0)}, {"pos": Vector3(0, 0, 1.5)}]
	assert_eq(Interactor.pick_best(Vector3.ZERO, FORWARD, c), 0)
