class_name Goat
extends Critter
## A village goat: grazes with its head down, ambles a few steps, grazes again.

const BLEAT := preload("res://assets/audio/goat_bleat.wav")
const HEAD_UP := Vector3(0, 0.95, 0.4)
const HEAD_DOWN := Vector3(0, 0.38, 0.5)

static var _mesh_cache: Dictionary = {}

@export var coat := Color("e6dcc8")

var _grazing := false


func _ready() -> void:
	walk_speed = 0.45
	call_sound = BLEAT
	call_gap = Vector2(25.0, 60.0)
	super()


func _begin_idle() -> void:
	super()
	_grazing = _rng.randf() < 0.7


func _pose_idle(delta: float) -> void:
	var target := HEAD_DOWN if _grazing else HEAD_UP
	head.position = head.position.lerp(target, clampf(3.0 * delta, 0.0, 1.0))
	head.rotation.x = lerpf(head.rotation.x, 0.9 if _grazing else 0.0, clampf(3.0 * delta, 0, 1))
	body.position.y = 0.0
	if _grazing:
		head.position.z += sin(_phase * 9.0) * 0.0015


func _pose_walk() -> void:
	head.position = HEAD_UP
	head.rotation.x = 0.0
	body.position.y = absf(sin(_phase * 7.0)) * 0.02


func _build() -> void:
	_attach(_meshes(coat), HEAD_UP)


static func _meshes(color: Color) -> Array:
	var key := color.to_html()
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var dark := color.darkened(0.45)
	var parts: Array = [
		[Chicken._sphere(0.24, Vector3(0.78, 0.75, 1.6)), at(Vector3(0, 0.6, 0)), color],
		[
			Chicken._sphere(0.1, Vector3(0.8, 1.6, 0.8)),
			at(Vector3(0, 0.82, 0.3), Vector3(0.6, 0, 0)),
			color
		],
		[
			Chicken._sphere(0.04, Vector3(1, 1, 1.3)),
			at(Vector3(0, 0.66, -0.4), Vector3(-0.8, 0, 0)),
			color
		],
	]
	for x: float in [-0.1, 0.1]:
		for z: float in [-0.22, 0.22]:
			parts.append([Chicken._sphere(0.04, Vector3(1, 8.0, 1)), at(Vector3(x, 0.3, z)), color])
			parts.append(
				[Chicken._sphere(0.045, Vector3(1, 0.7, 1.1)), at(Vector3(x, 0.02, z)), dark]
			)
	var head: Array = [
		[Chicken._sphere(0.085, Vector3(0.85, 0.95, 1.4)), at(Vector3.ZERO), color],
		[Chicken._sphere(0.04, Vector3(1.0, 0.7, 1.0)), at(Vector3(0, -0.02, 0.12)), dark],
		[
			Chicken._sphere(0.05, Vector3(2.0, 0.5, 1.0)),
			at(Vector3(-0.1, 0.03, -0.03), Vector3(0, 0, 0.5)),
			color
		],
		[
			Chicken._sphere(0.05, Vector3(2.0, 0.5, 1.0)),
			at(Vector3(0.1, 0.03, -0.03), Vector3(0, 0, -0.5)),
			color
		],
		[
			Chicken._sphere(0.02, Vector3(1, 3.5, 1)),
			at(Vector3(-0.04, 0.12, -0.04), Vector3(-0.6, 0, 0.15)),
			dark
		],
		[
			Chicken._sphere(0.02, Vector3(1, 3.5, 1)),
			at(Vector3(0.04, 0.12, -0.04), Vector3(-0.6, 0, -0.15)),
			dark
		],
		[Chicken._sphere(0.02, Vector3(0.8, 2.0, 0.8)), at(Vector3(0, -0.1, 0.1)), dark],
	]
	_mesh_cache[key] = [Toon.merge(parts), Toon.merge(head)]
	return _mesh_cache[key]
