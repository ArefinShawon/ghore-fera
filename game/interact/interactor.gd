class_name Interactor
extends Area3D
## Lives on the player. Picks the best Interactable in reach each frame.

signal target_changed(target: Interactable)

## How much facing a target counts against distance (metres per unit of dot product).
const FACING_WEIGHT := 0.8

var target: Interactable


## Lower score wins: near, in front, high priority.
static func score(from: Vector3, forward: Vector3, to: Vector3, priority: float) -> float:
	var offset := to - from
	offset.y = 0.0
	var dist := offset.length()
	var facing := forward.dot(offset.normalized()) if dist > 0.001 else 1.0
	return dist - facing * FACING_WEIGHT - priority


static func pick_best(from: Vector3, forward: Vector3, candidates: Array) -> int:
	var best := -1
	var best_score := INF
	for i in candidates.size():
		var c: Dictionary = candidates[i]
		var s := score(from, forward, c["pos"], c.get("priority", 0.0))
		if s < best_score:
			best_score = s
			best = i
	return best


func _ready() -> void:
	collision_layer = 0
	collision_mask = 0
	set_collision_mask_value(Interactable.LAYER, true)
	monitorable = false
	var shape := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.6
	shape.shape = sphere
	add_child(shape)


func _physics_process(_delta: float) -> void:
	var player := get_parent() as Player
	var areas := get_overlapping_areas()
	var found: Array[Interactable] = []
	var candidates := []
	for a in areas:
		if a is Interactable and (a as Interactable).enabled:
			found.append(a)
			candidates.append(
				{"pos": a.global_position, "priority": (a as Interactable).pick_priority}
			)
	var forward := Vector3.FORWARD
	if player:
		forward = player.model.global_basis.z
	var idx := pick_best(global_position, forward, candidates)
	var next: Interactable = found[idx] if idx >= 0 else null
	if next != target:
		target = next
		target_changed.emit(target)
