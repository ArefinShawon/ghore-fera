class_name Avatar
extends Node3D
## The boy or girl: a rigged, toon-shaded character that idles, walks and runs
## with the player's speed. Falls back to a static placeholder figure when the
## character files are missing. Faces +Z.

const CHARACTERS := {
	"boy": "res://assets/models/characters/Superhero_Male_FullBody.gltf",
	"girl": "res://assets/models/characters/Superhero_Female_FullBody.gltf",
}
const ANIMS := "res://assets/animations/avatar_anims.res"
const OUTLINE := 0.012
## Above this speed the walk cycle gives way to the jog.
const RUN_BLEND_SPEED := 3.6
const FADE := 0.2
const TROUSERS := Color("e9dcc0")
const HAIR := Color("241a2c")

var _player: AnimationPlayer
var _current := ""


static func build(gender: String, outfit: Color) -> Avatar:
	var avatar := Avatar.new()
	avatar.name = "Model"
	var path: String = CHARACTERS.get(gender, "")
	if ResourceLoader.exists(path) and ResourceLoader.exists(ANIMS):
		avatar._attach_character(load(path) as PackedScene, gender, outfit)
	else:
		avatar.add_child(PlaceholderModel.build(gender, outfit))
	return avatar


## Clip that fits a ground speed in m/s.
static func clip_for_speed(speed: float) -> String:
	if speed < 0.1:
		return "Idle"
	return "Walk" if speed < RUN_BLEND_SPEED else "Jog_Fwd"


## Playback rate so feet keep up with the ground at that speed.
static func clip_rate(speed: float) -> float:
	if speed < 0.1:
		return 1.0
	if speed < RUN_BLEND_SPEED:
		return clampf(speed / Player.WALK_SPEED, 0.6, 1.4)
	return clampf(speed / Player.RUN_SPEED, 0.8, 1.2)


func set_speed(speed: float) -> void:
	if _player == null:
		return
	var clip := clip_for_speed(speed)
	if clip != _current:
		_current = clip
		_player.play(clip, FADE)
	_player.speed_scale = clip_rate(speed)


func current_clip() -> String:
	return _current


func _attach_character(scene: PackedScene, gender: String, outfit: Color) -> void:
	var body := scene.instantiate()
	add_child(body)
	for mi in body.find_children("*", "MeshInstance3D", true, false):
		_toonify(mi as MeshInstance3D)
	_dress(body.find_children("*", "Skeleton3D", true, false)[0] as Skeleton3D, gender, outfit)
	_player = AnimationPlayer.new()
	_player.name = "Anim"
	body.add_child(_player)
	_player.root_node = _player.get_path_to(body)
	_player.add_animation_library("", load(ANIMS) as AnimationLibrary)
	set_speed(0.0)


func _toonify(mi: MeshInstance3D) -> void:
	for i in mi.mesh.get_surface_count():
		var src := mi.mesh.surface_get_material(i) as BaseMaterial3D
		if src:
			mi.set_surface_override_material(i, Toon.from_standard(src, OUTLINE))


## The stand-in body is bare, so it gets simple rigid clothes riding on its bones.
func _dress(skel: Skeleton3D, gender: String, outfit: Color) -> void:
	_garment(skel, "spine_01", "neck_01", 0.2, 1.0, outfit)
	_garment(skel, "spine_03", "neck_01", 0.21, 1.0, outfit)
	_garment(skel, "pelvis", "spine_01", 0.19, 1.0, TROUSERS)
	var leg_reach := 1.0 if gender == "girl" else 0.55
	for side in ["_l", "_r"]:
		_garment(skel, "upperarm" + side, "lowerarm" + side, 0.065, 1.0, outfit)
		_garment(skel, "thigh" + side, "calf" + side, 0.11, 1.0, TROUSERS)
		_garment(skel, "calf" + side, "foot" + side, 0.085, leg_reach, TROUSERS)
	_garment(skel, "Head", "Head", 0.13, 0.0, HAIR)


## A capsule hugging the bone from `from` toward `to` (a sphere cap on the head
## when both are the same bone).
func _garment(
	skel: Skeleton3D, from: String, to: String, radius: float, reach: float, color: Color
) -> void:
	var a := skel.find_bone(from)
	var b := skel.find_bone(to)
	var attach := BoneAttachment3D.new()
	attach.bone_name = from
	skel.add_child(attach)
	var mi := MeshInstance3D.new()
	mi.material_override = Toon.material(color, OUTLINE)
	if a == b:
		var sphere := SphereMesh.new()
		sphere.radius = radius
		sphere.height = radius * 2.0
		sphere.radial_segments = 12
		sphere.rings = 6
		mi.mesh = sphere
		mi.position = Vector3(0.0, 0.1, -0.02)
	else:
		var rest_a := skel.get_bone_global_rest(a)
		var along := rest_a.basis.inverse() * (skel.get_bone_global_rest(b).origin - rest_a.origin)
		var length := along.length() * reach
		var capsule := CapsuleMesh.new()
		capsule.radius = radius
		capsule.height = maxf(length, radius * 2.0 + 0.01)
		capsule.radial_segments = 12
		capsule.rings = 4
		mi.mesh = capsule
		var dir := along.normalized()
		var up := Vector3.UP.cross(dir)
		var axis := up.normalized() if up.length() > 0.001 else Vector3.RIGHT
		mi.transform = Transform3D(
			Basis(axis, Vector3.UP.angle_to(dir)), dir * length * 0.5
		)
	attach.add_child(mi)
