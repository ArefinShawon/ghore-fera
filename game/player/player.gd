class_name Player
extends CharacterBody3D
## Third-person movement relative to the camera. Joystick or WASD (+Shift to run).

const WALK_SPEED := 2.2
const RUN_SPEED := 5.0
const ACCEL := 12.0
const DECEL := 14.0
const TURN_SPEED := 10.0
const HOLD_OFFSET := Vector3(0.0, 0.85, 0.32)

var joystick: TouchJoystick
var camera_rig: Node3D
var speed := 0.0
## Set while a dialogue or menu owns the screen; the player stands still.
var input_locked := false
## What the player is carrying (grain bowl, watering can), or null.
var held: Node3D

@onready var model: Avatar = $Model


func _physics_process(delta: float) -> void:
	var input := _read_input()
	var running := input.length() > TouchJoystick.RUN_THRESHOLD or Input.is_key_pressed(KEY_SHIFT)
	var target_speed := 0.0
	if input.length() > 0.0:
		target_speed = RUN_SPEED if running else WALK_SPEED

	var yaw := camera_rig.global_rotation.y if camera_rig else 0.0
	var dir := Vector3(input.x, 0.0, input.y).rotated(Vector3.UP, yaw)
	if dir.length() > 1.0:
		dir = dir.normalized()

	var target_vel := dir.normalized() * target_speed if dir.length() > 0.0 else Vector3.ZERO
	var rate := ACCEL if target_speed > 0.0 else DECEL
	var flat := Vector3(velocity.x, 0.0, velocity.z).move_toward(target_vel, rate * delta)
	velocity.x = flat.x
	velocity.z = flat.z
	if not is_on_floor():
		velocity.y -= 9.8 * delta
	move_and_slide()
	speed = flat.length()
	model.set_speed(speed)

	if flat.length() > 0.1:
		var target_yaw := atan2(flat.x, flat.z)
		model.rotation.y = lerp_angle(
			model.rotation.y, target_yaw, clampf(TURN_SPEED * delta, 0.0, 1.0)
		)


## Carry `item` in front of the chest. The previous item, if any, is returned.
func hold(item: Node3D) -> Node3D:
	var old := release()
	held = item
	if item.get_parent():
		item.get_parent().remove_child(item)
	model.add_child(item)
	item.transform = Transform3D(Basis.IDENTITY, HOLD_OFFSET)
	return old


## Stop carrying; the item is detached and handed back to the caller.
func release() -> Node3D:
	var item := held
	held = null
	if item and item.get_parent():
		item.get_parent().remove_child(item)
	return item


func _read_input() -> Vector2:
	if input_locked:
		return Vector2.ZERO
	var v := joystick.output if joystick else Vector2.ZERO
	if v == Vector2.ZERO:
		v = Vector2(
			float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
			float(Input.is_key_pressed(KEY_S)) - float(Input.is_key_pressed(KEY_W))
		)
		if v.length() > 1.0:
			v = v.normalized()
		if Input.is_key_pressed(KEY_SHIFT) and v != Vector2.ZERO:
			v = v.normalized()
	return v
