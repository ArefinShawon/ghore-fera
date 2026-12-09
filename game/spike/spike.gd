extends Node3D
## The nanabari courtyard: world, player, Nani, today's chores, HUD and sound.

const PLAYER_SCRIPT := preload("res://game/player/player.gd")
const CAMERA_SCRIPT := preload("res://game/player/camera_rig.gd")

var sun: DirectionalLight3D
var day: DayCycle
var player: Player
var hud: Hud
var action_button: ActionButton
var dialogue: DialogueBox
var audio: AudioDirector
var book: ChoreBook
var chores: Array[Chore] = []
var _clock_timer := 0.0
var _assign_after_talk := false


func _ready() -> void:
	_build_world_look()
	add_child(Courtyard.new())
	player = _build_player()
	var rig := _build_camera(player)
	_build_ui()
	player.joystick = hud.joystick
	player.camera_rig = rig
	rig.joystick = hud.joystick
	_build_audio()
	_build_chores()
	_build_nani()
	_wire_interaction()
	Game.settings_changed.connect(_apply_settings)
	_apply_settings()


func _build_world_look() -> void:
	day = WorldLook.build(self, 8.5)
	sun = day.sun
	day.hold_at_dusk = true
	day.day_ended.connect(_on_day_ended)


func _build_audio() -> void:
	audio = AudioDirector.new()
	audio.day = day
	audio.player = player
	add_child(audio)
	action_button.used.connect(func(_t: Interactable) -> void: audio.play_ui())
	var cow := Cow.new()
	cow.audio = audio
	cow.position = Vector3(-7.4, 0, -2.2)
	cow.rotation.y = 2.7
	add_child(cow)
	_build_critters()


func _build_critters() -> void:
	for spec: Array in [
		[Vector3(3.5, 0, -0.5), Color("e6dcc8")], [Vector3(6.5, 0, -3.0), Color("7a5236")]
	]:
		var goat := Goat.new()
		goat.name = "Goat%d" % get_child_count()
		goat.home = spec[0]
		goat.position = spec[0]
		goat.roam = 2.5
		goat.coat = spec[1]
		goat.audio = audio
		goat.scale = Vector3.ONE * 1.25
		add_child(goat)
	for i in 3:
		var duck := Duck.new()
		duck.name = "Duck%d" % i
		duck.home = Vector3(11, 0, 5)
		duck.position = Vector3(11 + (i - 1) * 1.5, 0, 5 + (i % 2) * 1.2)
		duck.roam = 3.8
		duck.audio = audio
		add_child(duck)
	var paddy := Paddy.new()
	paddy.position = Vector3(-25, 0, 6)
	add_child(paddy)


func _build_nani() -> void:
	var nani := Nani.new()
	nani.position = Vector3(2.2, 0, -4.6)
	nani.player = player
	nani.book = book
	nani.talk_requested.connect(_on_talk)
	add_child(nani)


func _wire_interaction() -> void:
	var interactor := Interactor.new()
	interactor.position.y = 0.8
	interactor.target_changed.connect(
		func(t: Interactable) -> void:
			if not dialogue.is_open():
				action_button.set_target(t)
	)
	player.add_child(interactor)
	action_button.used.connect(func(t: Interactable) -> void: t.interact(player))
	dialogue.finished.connect(_on_dialogue_finished.bind(interactor))


func _build_chores() -> void:
	book = ChoreBook.from_dict(Game.save.chores)
	book.start_day(Game.save.day)
	book.changed.connect(_on_chores_changed)
	book.completed.connect(_on_chore_completed)
	for chore: Chore in [FeedChickens.new(), WaterPlants.new(), CatchFish.new(), HarvestRice.new()]:
		chore.setup(book, player, audio)
		add_child(chore)
		chores.append(chore)
	hud.set_coins(Game.save.coins)
	hud.show_chores(book)


func _on_chores_changed() -> void:
	Game.save.chores = book.to_dict()
	Game.save_game()
	hud.show_chores(book)


func _on_chore_completed(_id: String, reward: int) -> void:
	Game.save.coins += reward
	Game.save_game()
	var cam := get_viewport().get_camera_3d()
	var from := cam.unproject_position(player.global_position + Vector3(0, 1.8, 0))
	hud.fly_reward(from, reward, Game.save.coins)
	audio.play_sfx("chime")
	Game.vibrate(50)


func _on_day_ended() -> void:
	Game.save.day += 1
	book.start_day(Game.save.day)
	Game.save_game()
	# Fade out at dusk, reset to dawn behind the black, fade back in.
	player.input_locked = true
	hud.fade_through(
		day.begin_next_day,
		tr("HUD_DAY") % Lang.num(Game.save.day),
		func() -> void: player.input_locked = false
	)


func _on_talk(lines: Array) -> void:
	_assign_after_talk = not book.assigned
	player.input_locked = true
	player.joystick.visible = false
	action_button.visible = false
	dialogue.show_lines(lines)


func _on_dialogue_finished(interactor: Interactor) -> void:
	player.input_locked = false
	player.joystick.visible = true
	action_button.set_target(interactor.target)
	if _assign_after_talk:
		_assign_after_talk = false
		book.assign()


func _process(delta: float) -> void:
	_clock_timer -= delta
	if _clock_timer <= 0.0:
		_clock_timer = 0.5
		hud.set_time(Game.save.day, DayCycle.period_key(day.hour), DayCycle.clock(day.hour))


func _build_player() -> Player:
	var p: Player = PLAYER_SCRIPT.new()
	var shape := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.3
	capsule.height = 1.5
	shape.shape = capsule
	shape.position.y = 0.75
	p.add_child(shape)

	var model := Avatar.build(Game.save.gender, Game.save.outfit_color())
	model.rotation.y = PI  # face into the courtyard, away from the camera
	p.add_child(model)

	p.position = Vector3(0, 0.1, 2)
	add_child(p)
	return p


func _build_camera(target: Player) -> CameraRig:
	var rig: CameraRig = CAMERA_SCRIPT.new()
	var arm := SpringArm3D.new()
	arm.name = "SpringArm3D"
	arm.margin = 0.2
	var probe := SphereShape3D.new()
	probe.radius = 0.25
	arm.shape = probe
	arm.add_excluded_object(target.get_rid())
	var cam := Camera3D.new()
	cam.fov = 60.0
	arm.add_child(cam)
	rig.add_child(arm)
	rig.target = target
	rig.position = target.position + Vector3(0, 1.4, 0)
	add_child(rig)
	return rig


func _build_ui() -> void:
	var canvas := CanvasLayer.new()
	add_child(canvas)
	hud = Hud.new()
	# Themes don't pass through CanvasLayer, so the HUD root carries it.
	hud.theme = get_tree().root.theme
	canvas.add_child(hud)
	action_button = hud.action_button
	dialogue = hud.dialogue


func _apply_settings() -> void:
	var preset: Quality.Preset = Game.settings.quality
	Quality.apply(preset, get_viewport(), sun)
	if hud.overlay:
		hud.overlay.set_preset_name(Quality.NAMES[preset])
