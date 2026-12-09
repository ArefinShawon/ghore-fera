class_name FeedChickens
extends Chore
## Pick up the grain bowl from the veranda, then hold the button in the yard
## to scatter grain. The hens come running and peck.

const BOWL_HOME := Vector3(-3.4, 0.5, -6.5)
const YARD := Vector3(-4.5, 0.0, 3.0)
const HEN_COLORS := [
	Color("f3ede0"), Color("b8743c"), Color("f3ede0"), Color("7a4a2a"), Color("d9a066")
]

var bowl: Node3D
var pick: Interactable
var scatter: Interactable
var hens: Array[Chicken] = []


func _ready() -> void:
	chore_id = "feed_chickens"
	bowl = _build_bowl()
	bowl.position = BOWL_HOME
	add_child(bowl)
	pick = make_interactable("ACTION_PICK_UP", BOWL_HOME + Vector3(0, 0.2, 0), 1.6)
	pick.interacted.connect(_on_pick)
	scatter = make_interactable("ACTION_SCATTER", YARD, 5.5, 1.0)
	scatter.interacted.connect(_on_scatter)
	scatter.hold_started.connect(func() -> void: sfx("cluck"))
	for i in HEN_COLORS.size():
		var hen := Chicken.new()
		hen.name = "Hen%d" % i
		hen.home = YARD
		hen.roam = 3.5
		hen.feather = HEN_COLORS[i]
		hen.position = YARD + Vector3(cos(i * 1.3) * 2.0, 0, sin(i * 1.3) * 2.0)
		add_child(hen)
		hens.append(hen)


func _process(_delta: float) -> void:
	var carrying := player != null and player.held == bowl
	pick.enabled = is_active() and player != null and player.held == null
	scatter.enabled = is_active() and carrying


func _on_pick(_p: Player) -> void:
	player.hold(bowl)


func _on_scatter(_p: Player) -> void:
	var forward := player.model.global_basis.z
	var hand := player.global_position + Vector3(0, 0.9, 0) + forward * 0.3
	burst(hand, (forward + Vector3.UP * 0.6).normalized(), Color("e8c45a"), 40, 3.2)
	sfx("grain_scatter")
	var spot := player.global_position + forward * 1.6
	for hen in hens:
		hen.call_to(spot)
	# Put the bowl back on the veranda.
	player.release()
	add_child(bowl)
	bowl.position = BOWL_HOME
	bowl.rotation = Vector3.ZERO
	get_tree().create_timer(1.2).timeout.connect(finish)


func _build_bowl() -> Node3D:
	var b := Node3D.new()
	b.name = "GrainBowl"
	part(b, cylinder(0.2, 0.13, 0.12), Vector3(0, 0.06, 0), Color("9a6a3c"))
	part(b, cylinder(0.18, 0.18, 0.02), Vector3(0, 0.115, 0), Color("e8c45a"), 0.0)
	return b
