class_name CameraRig
extends Node3D
## Third-person orbit camera. Drag (touch or mouse) on the right side to orbit,
## pinch or mouse wheel to zoom. A SpringArm3D keeps it out of walls.

const MIN_DIST := 2.5
const MAX_DIST := 8.0
const MIN_PITCH := deg_to_rad(-55.0)
const MAX_PITCH := deg_to_rad(-5.0)
const RECENTER_DELAY := 1.5
const RECENTER_SPEED := 1.2

@export var orbit_sensitivity := 0.006
@export var follow_smoothing := 10.0

var target: Node3D
var joystick: TouchJoystick
var _pitch := deg_to_rad(-18.0)
var _touches: Dictionary = {}
var _pinch_start_dist := 0.0
var _pinch_start_len := 0.0
var _idle_time := 0.0

@onready var arm: SpringArm3D = $SpringArm3D


func _ready() -> void:
	arm.spring_length = 5.0
	arm.rotation.x = _pitch


func _process(delta: float) -> void:
	_idle_time += delta
	if target:
		var goal := target.global_position + Vector3(0, 1.4, 0)
		global_position = global_position.lerp(goal, clampf(follow_smoothing * delta, 0.0, 1.0))
		_recenter(delta)


## While the player walks and the camera hasn't been touched for a moment,
## ease the camera back behind the player.
func _recenter(delta: float) -> void:
	var player := target as Player
	if player == null or player.speed < 0.5 or _idle_time < RECENTER_DELAY:
		return
	var behind := player.model.rotation.y + PI
	rotation.y = lerp_angle(rotation.y, behind, clampf(RECENTER_SPEED * delta, 0.0, 1.0))


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if joystick and joystick.owns_touch(t.index):
			return
		if t.pressed:
			_touches[t.index] = t.position
		else:
			_touches.erase(t.index)
		_pinch_start_dist = _pinch_distance()
		_pinch_start_len = arm.spring_length
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if not _touches.has(d.index):
			return
		_touches[d.index] = d.position
		if _touches.size() >= 2:
			var dist := _pinch_distance()
			if _pinch_start_dist > 0.0:
				arm.spring_length = clampf(
					_pinch_start_len * _pinch_start_dist / dist, MIN_DIST, MAX_DIST
				)
		else:
			_orbit(d.relative)
	elif event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			arm.spring_length = clampf(arm.spring_length - 0.4, MIN_DIST, MAX_DIST)
		elif mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			arm.spring_length = clampf(arm.spring_length + 0.4, MIN_DIST, MAX_DIST)


func _orbit(relative: Vector2) -> void:
	_idle_time = 0.0
	rotation.y -= relative.x * orbit_sensitivity
	_pitch = clampf(_pitch - relative.y * orbit_sensitivity, MIN_PITCH, MAX_PITCH)
	arm.rotation.x = _pitch


func _pinch_distance() -> float:
	if _touches.size() < 2:
		return 0.0
	var pts: Array = _touches.values()
	return (pts[0] as Vector2).distance_to(pts[1] as Vector2)
