class_name HarvestRice
extends Chore
## A ripe strip of rice beside the paddy, in three sections. Hold the button
## at each one to cut it; a golden sheaf is left on the bank.

const PLOT := Vector3(-25.0, 0.0, -6.0)
const SECTION := Vector2(4.0, 4.0)
const STATIONS := [-4.0, 0.0, 4.0]
const HOLD := 1.2
const GOLD := Color("d9b44a")

var cut: Array[bool] = [false, false, false]
var spots: Array[Interactable] = []
var _rice: Array[Node3D] = []
var _sheaves: Array[Node3D] = []


func _ready() -> void:
	chore_id = "harvest_rice"
	part(self, _box(Vector3(12.4, 0.05, 4.4)), PLOT + Vector3(0, 0.025, 0), Paddy.MUD, 0.0)
	for i in STATIONS.size():
		var x: float = PLOT.x + STATIONS[i]
		var field := Paddy.rice_field(SECTION - Vector2(0.4, 0.4), true, 30 + i)
		field.position = Vector3(x, 0, PLOT.z)
		add_child(field)
		_rice.append(field)
		var sheaf := _build_sheaf()
		sheaf.position = Vector3(x, 0, PLOT.z + 3.0)
		sheaf.visible = false
		add_child(sheaf)
		_sheaves.append(sheaf)
		var spot := make_interactable("ACTION_CUT", Vector3(x, 0.4, PLOT.z + 2.4), 2.0, HOLD)
		spot.interacted.connect(_on_cut.bind(i))
		spot.hold_started.connect(func() -> void: sfx("grain_scatter"))
		spots.append(spot)
	var body := StaticBody3D.new()
	var shape := CollisionShape3D.new()
	var box := BoxShape3D.new()
	box.size = Vector3(12.4, 1.0, 4.4)
	shape.shape = box
	shape.position = PLOT + Vector3(0, 0.5, 0)
	body.add_child(shape)
	add_child(body)


func _process(_delta: float) -> void:
	if book == null:
		return
	if book.is_done(chore_id):
		for i in cut.size():
			_set_cut(i, true)
	elif not is_active():
		for i in cut.size():
			_set_cut(i, false)
	var free_hands := player != null and player.held == null
	for i in spots.size():
		spots[i].enabled = is_active() and free_hands and not cut[i]


func _on_cut(_p: Player, index: int) -> void:
	_set_cut(index, true)
	burst(_sheaves[index].global_position + Vector3(0, 0.6, 0), Vector3.UP, GOLD, 24, 2.2)
	if not cut.has(false):
		finish()


func _set_cut(index: int, value: bool) -> void:
	cut[index] = value
	_rice[index].visible = not value
	_sheaves[index].visible = value


func _build_sheaf() -> Node3D:
	var s := Node3D.new()
	for k in 7:
		var a := TAU * k / 7.0
		var stalk := part(
			s, cylinder(0.02, 0.05, 0.8), Vector3(cos(a) * 0.1, 0.4, sin(a) * 0.1), GOLD, 0.006
		)
		stalk.rotation = Vector3(sin(a) * 0.12, 0, -cos(a) * 0.12)
	part(s, cylinder(0.11, 0.11, 0.05), Vector3(0, 0.3, 0), Color("8a6a45"), 0.0)
	return s


static func _box(size: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = size
	return b
