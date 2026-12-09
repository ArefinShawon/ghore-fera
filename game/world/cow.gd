class_name Cow
extends Node3D
## A tethered cow by the haystack: grazes, idles, and moos now and then.

const MOO := preload("res://assets/audio/cow_moo.wav")
const CALM := ["Eating", "Idle", "Eating", "Idle_2"]

var audio: AudioDirector
var _anim: AnimationPlayer
var _moo: AudioStreamPlayer3D
var _moo_timer := 12.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = 5
	var model := Props.spawn("cow", 1.45, 0.015)
	add_child(model)
	_anim = model.find_children("*", "AnimationPlayer", true, false)[0]
	_anim.animation_finished.connect(func(_n: StringName) -> void: _next_anim())
	_next_anim()

	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(0.8, 1.4, 2.0)
	shape.shape = box
	shape.position.y = 0.7
	body.add_child(shape)
	add_child(body)

	_moo = AudioStreamPlayer3D.new()
	_moo.stream = MOO
	_moo.bus = "SFX"
	_moo.position.y = 1.2
	_moo.max_distance = 30.0
	_moo.unit_size = 5.0
	add_child(_moo)


func _next_anim() -> void:
	_anim.play(CALM[_rng.randi_range(0, CALM.size() - 1)])


func _process(delta: float) -> void:
	if audio == null or not audio.started:
		return
	_moo_timer -= delta
	if _moo_timer <= 0.0:
		_moo_timer = _rng.randf_range(15.0, 35.0)
		_moo.pitch_scale = _rng.randf_range(0.93, 1.05)
		_moo.play()
