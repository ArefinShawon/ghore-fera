class_name Critter
extends Node3D
## Shared behaviour for ambient yard animals: idle, then amble to a nearby spot, repeat.
## Subclasses build `body` and `head` and animate them in the _pose hooks.

enum State { IDLE, WALK }

const TURN_SPEED := 6.0

@export var home := Vector3.ZERO
@export var roam := 3.0

var state := State.IDLE
var walk_speed := 0.5
var body: MeshInstance3D
var head: MeshInstance3D
var _goal := Vector3.ZERO
var _timer := 0.0
var _phase := 0.0
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	_rng.seed = hash(name) + int(home.x * 100.0 + home.z * 10.0)
	_build()
	_timer = _rng.randf_range(0.0, 3.0)


func _process(delta: float) -> void:
	_phase += delta
	_timer -= delta
	if state == State.WALK:
		if _step_toward(delta):
			_begin_idle()
		_pose_walk()
	else:
		_pose_idle(delta)
		if _timer <= 0.0:
			_begin_walk()


func _begin_idle() -> void:
	state = State.IDLE
	_timer = _rng.randf_range(3.0, 8.0)


func _begin_walk() -> void:
	var a := _rng.randf_range(0.0, TAU)
	var r := _rng.randf_range(0.3, 1.0) * roam
	_goal = home + Vector3(cos(a) * r, 0.0, sin(a) * r)
	state = State.WALK


## Returns true on arrival.
func _step_toward(delta: float) -> bool:
	var to := _goal - position
	to.y = 0.0
	if to.length() < 0.1:
		return true
	rotation.y = lerp_angle(rotation.y, atan2(to.x, to.z), clampf(TURN_SPEED * delta, 0.0, 1.0))
	position += to.normalized() * minf(walk_speed * delta, to.length())
	return false


func _build() -> void:
	pass


func _pose_idle(_delta: float) -> void:
	pass


func _pose_walk() -> void:
	pass


## Two merged meshes (body, head) that every animal of one colour shares.
func _attach(meshes: Array, head_at: Vector3) -> void:
	body = MeshInstance3D.new()
	body.mesh = meshes[0]
	body.material_override = Toon.vertex_color_material(0.01)
	add_child(body)
	head = MeshInstance3D.new()
	head.mesh = meshes[1]
	head.material_override = Toon.vertex_color_material(0.01)
	head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	head.position = head_at
	body.add_child(head)


static func at(p: Vector3, euler := Vector3.ZERO) -> Transform3D:
	return Transform3D(Basis.from_euler(euler), p)
