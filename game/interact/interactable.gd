class_name Interactable
extends Area3D
## Something the player can act on. The action button shows `action_key`
## (a translation key) when this is the best target in reach.

signal interacted(player: Player)
## Emitted while the action button is held on a hold target.
signal hold_started
signal hold_stopped

## Physics layer shared with Interactor.
const LAYER := 3

@export var action_key := "ACTION_TALK"
@export var pick_priority := 0.0
@export var reach := 1.8
## Disabled interactables are skipped by the Interactor.
@export var enabled := true
## Seconds the action button must be held; 0 means a tap.
@export var hold_seconds := 0.0


func _ready() -> void:
	collision_layer = 0
	set_collision_layer_value(LAYER, true)
	collision_mask = 0
	monitoring = false
	if get_child_count() == 0:
		var shape := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = reach
		shape.shape = sphere
		add_child(shape)


func interact(player: Player) -> void:
	interacted.emit(player)
