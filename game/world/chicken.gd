class_name Chicken
extends Node3D
## A yard hen. Wanders near home, pecks, and runs over when grain is thrown.

enum State { IDLE, WALK, PECK, RUN }

const WALK_SPEED := 0.55
const RUN_SPEED := 2.6
const TURN_SPEED := 8.0

static var _mesh_cache: Dictionary = {}

@export var home := Vector3.ZERO
@export var roam := 4.0
@export var feather := Color("f3ede0")

var state := State.IDLE
var _goal := Vector3.ZERO
var _timer := 0.0
var _phase := 0.0
var _rng := RandomNumberGenerator.new()
var _body: Node3D
var _head: Node3D


func _ready() -> void:
	_rng.seed = hash(name) + int(home.x * 100.0)
	_build()
	_timer = _rng.randf_range(0.0, 2.0)


## Run to `point` and peck there for a while (grain was thrown).
func call_to(point: Vector3) -> void:
	var offset := Vector3(_rng.randf_range(-0.6, 0.6), 0.0, _rng.randf_range(-0.6, 0.6))
	_goal = Vector3(point.x, 0.0, point.z) + offset
	state = State.RUN


func _process(delta: float) -> void:
	_phase += delta
	_timer -= delta
	match state:
		State.IDLE:
			_head.position.y = 0.36 + sin(_phase * 3.0) * 0.005
			if _timer <= 0.0:
				_pick_next()
		State.WALK, State.RUN:
			var speed := RUN_SPEED if state == State.RUN else WALK_SPEED
			if _step_toward(_goal, speed, delta):
				state = State.PECK
				_timer = _rng.randf_range(4.0, 7.0) if speed == RUN_SPEED else 1.5
		State.PECK:
			var bob := maxf(sin(_phase * 11.0), 0.0)
			_head.position = Vector3(0, 0.36 - bob * 0.2, 0.13 + bob * 0.06)
			_body.rotation.x = bob * 0.35
			if _timer <= 0.0:
				_head.position = Vector3(0, 0.36, 0.13)
				_body.rotation.x = 0.0
				state = State.IDLE
				_timer = _rng.randf_range(0.8, 2.5)


func _pick_next() -> void:
	if _rng.randf() < 0.35:
		state = State.PECK
		_timer = _rng.randf_range(1.0, 2.5)
		return
	var a := _rng.randf_range(0.0, TAU)
	var r := _rng.randf_range(0.0, roam)
	_goal = home + Vector3(cos(a) * r, 0.0, sin(a) * r)
	state = State.WALK


## Returns true on arrival.
func _step_toward(goal: Vector3, speed: float, delta: float) -> bool:
	var to := goal - position
	to.y = 0.0
	if to.length() < 0.1:
		return true
	var yaw := atan2(to.x, to.z)
	rotation.y = lerp_angle(rotation.y, yaw, clampf(TURN_SPEED * delta, 0.0, 1.0))
	position += to.normalized() * minf(speed * delta, to.length())
	# Little hop while moving.
	_body.position.y = absf(sin(_phase * (18.0 if speed > 1.0 else 10.0))) * 0.03
	return false


func _build() -> void:
	var meshes := _meshes(feather)
	_body = MeshInstance3D.new()
	(_body as MeshInstance3D).mesh = meshes[0]
	(_body as MeshInstance3D).material_override = Toon.vertex_color_material(0.01)
	add_child(_body)
	_head = MeshInstance3D.new()
	(_head as MeshInstance3D).mesh = meshes[1]
	(_head as MeshInstance3D).material_override = Toon.vertex_color_material(0.01)
	(_head as MeshInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_head.position = Vector3(0, 0.36, 0.13)
	_body.add_child(_head)


## Body and head as two merged meshes per feather colour, shared by all hens.
static func _meshes(color: Color) -> Array:
	var key := color.to_html()
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var red := Color("d23a2e")
	var at := func(p: Vector3) -> Transform3D: return Transform3D(Basis.IDENTITY, p)
	var body := (
		Toon
		. merge(
			[
				[_sphere(0.15, Vector3(1.0, 0.85, 1.25)), at.call(Vector3(0, 0.2, 0)), color],
				[
					_sphere(0.08, Vector3(0.6, 1.2, 0.8)),
					at.call(Vector3(0, 0.3, -0.16)),
					color.darkened(0.12)
				],
				[
					_sphere(0.012, Vector3(1, 9, 1)),
					at.call(Vector3(-0.05, 0.06, 0.02)),
					Color("e2a13a")
				],
				[
					_sphere(0.012, Vector3(1, 9, 1)),
					at.call(Vector3(0.05, 0.06, 0.02)),
					Color("e2a13a")
				],
			]
		)
	)
	var head := (
		Toon
		. merge(
			[
				[_sphere(0.075, Vector3.ONE), at.call(Vector3.ZERO), color],
				[_sphere(0.035, Vector3(0.5, 1.0, 1.4)), at.call(Vector3(0, 0.07, 0.0)), red],
				[
					_sphere(0.025, Vector3(0.6, 0.6, 1.4)),
					at.call(Vector3(0, -0.01, 0.08)),
					Color("e9b13c")
				],
				[_sphere(0.018, Vector3(0.6, 1.2, 0.6)), at.call(Vector3(0, -0.06, 0.05)), red],
			]
		)
	)
	_mesh_cache[key] = [body, head]
	return _mesh_cache[key]


static func _sphere(r: float, stretch: Vector3) -> Mesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 10
	s.rings = 6
	# Bake the stretch into the mesh so outlines stay even.
	var arr := s.get_mesh_arrays()
	var verts: PackedVector3Array = arr[Mesh.ARRAY_VERTEX]
	var norms: PackedVector3Array = arr[Mesh.ARRAY_NORMAL]
	for i in verts.size():
		verts[i] *= stretch
		norms[i] = (norms[i] / stretch).normalized()
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = norms
	var out := ArrayMesh.new()
	out.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return out
