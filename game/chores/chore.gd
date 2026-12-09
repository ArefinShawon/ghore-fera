class_name Chore
extends Node3D
## Base for one chore in the world: owns its props and interactables and
## tells the ChoreBook when it's done.

var chore_id := ""
var book: ChoreBook
var player: Player
var audio: AudioDirector


func setup(p_book: ChoreBook, p_player: Player, p_audio: AudioDirector) -> void:
	book = p_book
	player = p_player
	audio = p_audio


func is_active() -> bool:
	return book != null and book.is_active(chore_id)


func finish() -> void:
	if book:
		book.complete(chore_id)


func sfx(sfx_name: String) -> void:
	if audio:
		audio.play_sfx(sfx_name)


func make_interactable(action: String, at: Vector3, reach: float, hold := 0.0) -> Interactable:
	var it := Interactable.new()
	it.action_key = action
	it.reach = reach
	it.hold_seconds = hold
	it.position = at
	it.enabled = false
	add_child(it)
	return it


## A one-shot burst of small toon pieces (grain, water drops).
func burst(at: Vector3, dir: Vector3, color: Color, amount: int, speed: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	var box := BoxMesh.new()
	box.size = Vector3.ONE * 0.035
	box.material = Toon.material(color, 0.0)
	p.mesh = box
	p.amount = amount
	p.lifetime = 0.9
	p.one_shot = true
	p.explosiveness = 0.85
	p.direction = dir
	p.spread = 28.0
	p.initial_velocity_min = speed * 0.7
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, -9.8, 0)
	p.scale_amount_min = 0.6
	p.scale_amount_max = 1.2
	add_child(p)
	p.global_position = at
	p.emitting = true
	p.finished.connect(p.queue_free)
	return p


## Simple toon mesh part.
func part(
	parent: Node3D, mesh: Mesh, pos: Vector3, color: Color, outline := 0.01
) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = Toon.material(color, outline)
	parent.add_child(mi)
	return mi


static func cylinder(top: float, bottom: float, height: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = top
	c.bottom_radius = bottom
	c.height = height
	c.radial_segments = 16
	c.rings = 1
	return c
