class_name Duck
extends Critter
## A white duck paddling about the pond, dipping its head now and then.

const QUACK := preload("res://assets/audio/duck_quack.wav")
const WATER_Y := 0.07
const HEAD_AT := Vector3(0, 0.33, 0.17)

static var _mesh_cache: Dictionary = {}

@export var plumage := Color("f6f2ea")


func _ready() -> void:
	walk_speed = 0.35
	call_sound = QUACK
	call_gap = Vector2(15.0, 40.0)
	super()
	position.y = WATER_Y


func _pose_idle(delta: float) -> void:
	body.position.y = sin(_phase * 1.6) * 0.008
	var dip := maxf(sin(_phase * 0.7 + position.x), 0.8) - 0.8  # short dips, mostly up
	body.rotation.x = lerpf(body.rotation.x, dip * 1.6, clampf(4.0 * delta, 0.0, 1.0))
	head.position = HEAD_AT


func _pose_walk() -> void:
	body.position.y = sin(_phase * 3.0) * 0.006
	body.rotation.x = 0.0
	body.rotation.z = sin(_phase * 3.0) * 0.04


func _build() -> void:
	_attach(_meshes(plumage), HEAD_AT)


static func _meshes(color: Color) -> Array:
	var key := color.to_html()
	if _mesh_cache.has(key):
		return _mesh_cache[key]
	var orange := Color("e8962e")
	var body: Array = [
		[Chicken._sphere(0.13, Vector3(0.95, 0.8, 1.5)), at(Vector3(0, 0.1, 0)), color],
		[
			Chicken._sphere(0.06, Vector3(0.8, 0.6, 1.2)),
			at(Vector3(0, 0.15, -0.2), Vector3(-0.5, 0, 0)),
			color
		],
		[
			Chicken._sphere(0.05, Vector3(0.9, 2.2, 0.9)),
			at(Vector3(0, 0.25, 0.14), Vector3(0.3, 0, 0)),
			color
		],
	]
	var head: Array = [
		[Chicken._sphere(0.055, Vector3.ONE), at(Vector3.ZERO), color],
		[Chicken._sphere(0.03, Vector3(1.4, 0.5, 2.3)), at(Vector3(0, -0.01, 0.07)), orange],
	]
	_mesh_cache[key] = [Toon.merge(body), Toon.merge(head)]
	return _mesh_cache[key]
