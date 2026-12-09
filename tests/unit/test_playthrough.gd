extends GutTest
## Plays the first day end to end through the real action button:
## talk to Nani, do the four chores, check coins and the save.

const TEST_SAVE := "user://test_playthrough_save.json"

var world: Node3D
var _old_save: SaveData


func before_each() -> void:
	_old_save = Game.save
	Game.save = SaveData.new()
	Game.save.has_player = true
	Game.save_path = TEST_SAVE
	world = (load("res://game/spike/spike.tscn") as PackedScene).instantiate()
	add_child_autofree(world)
	world.day.running = false
	await wait_physics_frames(2)


func after_each() -> void:
	Game.save = _old_save
	Game.save_path = Game.SAVE_PATH
	if FileAccess.file_exists(TEST_SAVE):
		DirAccess.remove_absolute(TEST_SAVE)


## Stand at `pos` facing `look`, and wait until the button offers `action`.
func _go(pos: Vector3, look: Vector3, action: String) -> void:
	var p: Player = world.player
	p.global_position = pos
	p.velocity = Vector3.ZERO
	var to := look - pos
	p.model.rotation.y = atan2(to.x, to.z)
	for i in 30:
		await wait_physics_frames(1)
		var b: ActionButton = world.action_button
		if b.visible and b.target and b.target.action_key == action:
			return
	fail_test("button never offered %s at %s" % [action, pos])


func _tap() -> void:
	world.action_button._on_pressed()
	await wait_frames(2)


func _hold() -> void:
	var b: ActionButton = world.action_button
	var secs: float = b.target.hold_seconds
	b._on_down()
	await wait_seconds(secs + 0.2)
	b._on_up()


func _talk_to_nani() -> void:
	await _go(Vector3(2.2, 0.1, -3.2), Vector3(2.2, 0, -4.6), "ACTION_TALK")
	await _tap()
	var d: DialogueBox = world.dialogue
	for i in 20:
		if not d.is_open():
			break
		d._advance()
		d._advance()
		await wait_frames(1)


func test_first_day() -> void:
	var book: ChoreBook = world.book
	assert_false(book.assigned, "no chores before talking")

	await _talk_to_nani()
	assert_true(book.assigned, "Nani hands out chores")

	# Feed the hens.
	await _go(Vector3(-3.4, 0.1, -5.4), Vector3(-3.4, 0.5, -6.5), "ACTION_PICK_UP")
	await _tap()
	assert_not_null(world.player.held, "carrying the bowl")
	await _go(Vector3(-4.5, 0.1, 2.0), Vector3(-4.5, 0, 3.0), "ACTION_SCATTER")
	await _hold()
	await wait_seconds(1.5)
	assert_true(book.is_done("feed_chickens"))
	assert_null(world.player.held, "bowl went back")

	# Water the vegetables.
	await _go(Vector3(-6.4, 0.1, 8.4), Vector3(-6.4, 0, 9.6), "ACTION_PICK_UP")
	await _tap()
	await _go(Vector3(4.3, 0.1, 5.0), Vector3(6.0, 0, 5.0), "ACTION_FILL")
	await _hold()
	await _go(Vector3(-3.0, 0.1, 8.0), Vector3(-3.0, 0, 10.0), "ACTION_WATER")
	await _hold()
	await wait_seconds(1.5)
	assert_true(book.is_done("water_plants"))

	# Catch a fish: wait for the bite, then pull.
	await _go(Vector3(4.3, 0.1, 5.0), Vector3(6.0, 0, 5.0), "ACTION_FISH")
	await _tap()
	var fish: CatchFish = world.chores[2]
	for i in 600:
		if fish.state == CatchFish.State.BITE:
			break
		await wait_frames(1)
	assert_eq(fish.state, CatchFish.State.BITE, "a fish bites")
	await _tap()
	await wait_seconds(1.3)
	assert_true(book.is_done("catch_fish"))

	# Cut the ripe rice, section by section.
	for x: float in [-29.0, -25.0, -21.0]:
		await _go(Vector3(x, 0.1, -2.6), Vector3(x, 0, -4.0), "ACTION_CUT")
		await _hold()
		await wait_frames(2)
	assert_true(book.is_done("harvest_rice"))

	assert_true(book.all_done())
	assert_eq(Game.save.coins, 55)
	var saved := SaveData.load_from(TEST_SAVE)
	assert_eq(saved.coins, 55)
	assert_true(ChoreBook.from_dict(saved.chores).all_done())


func test_new_day_resets_chores() -> void:
	await _talk_to_nani()
	world.book.complete("catch_fish")
	world.day.day_ended.emit()
	assert_eq(Game.save.day, 2)
	assert_false(world.book.assigned)
	assert_false(world.book.is_done("catch_fish"))
