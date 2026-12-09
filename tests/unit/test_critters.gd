extends GutTest
## Goats and ducks settle into the world, wander near home and never leave it.


func test_goat_wanders_near_home() -> void:
	var goat := Goat.new()
	goat.home = Vector3(5, 0, 5)
	goat.position = goat.home
	goat.roam = 2.0
	add_child_autofree(goat)
	for i in 600:
		goat._process(0.1)
		assert_lt(goat.position.distance_to(goat.home), 2.2)


func test_duck_stays_on_the_water() -> void:
	var duck := Duck.new()
	duck.home = Vector3(11, 0, 5)
	duck.position = duck.home
	duck.roam = 3.8
	add_child_autofree(duck)
	for i in 600:
		duck._process(0.1)
		assert_almost_eq(duck.position.y, Duck.WATER_Y, 0.001)
		assert_lt(duck.position.distance_to(duck.home), 4.0)


func test_paddy_rice_is_one_draw() -> void:
	var paddy := Paddy.new()
	add_child_autofree(paddy)
	var rice := paddy.find_children("*", "MultiMeshInstance3D", false, false)
	assert_eq(rice.size(), 1)
	assert_gt((rice[0] as MultiMeshInstance3D).multimesh.instance_count, 100)


func test_calls_wait_for_audio_to_start() -> void:
	var audio := AudioDirector.new()
	var duck := Duck.new()
	duck.audio = audio
	add_child_autofree(audio)
	add_child_autofree(duck)
	var voice := (
		duck.find_children("*", "AudioStreamPlayer3D", false, false)[0] as AudioStreamPlayer3D
	)
	for i in 700:
		duck._process(0.1)
	assert_false(voice.playing, "silent before the first touch")
	audio.started = true
	for i in 700:
		duck._process(0.1)
		if voice.playing:
			break
	assert_true(voice.playing, "quacks once audio is on")
