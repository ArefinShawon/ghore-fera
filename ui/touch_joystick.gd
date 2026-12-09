class_name TouchJoystick
extends Control
## Floating joystick: appears where the thumb lands inside this control.
## `output` is in [-1, 1] on both axes; length > RUN_THRESHOLD means run.

const RUN_THRESHOLD := 0.85

@export var radius := 90.0
@export var dead_zone := 0.12

var output := Vector2.ZERO
var _touch_index := -1
var _center := Vector2.ZERO
var _knob := Vector2.ZERO


static func compute_output(
	center: Vector2, pos: Vector2, max_radius: float, dead: float
) -> Vector2:
	var offset := (pos - center) / max_radius
	if offset.length() > 1.0:
		offset = offset.normalized()
	if offset.length() < dead:
		return Vector2.ZERO
	return offset


func owns_touch(index: int) -> bool:
	return index == _touch_index


func _notification(what: int) -> void:
	# A hidden joystick never sees the release, so drop any held touch.
	if what == NOTIFICATION_VISIBILITY_CHANGED and not visible:
		_release()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var touch := event as InputEventScreenTouch
		if touch.pressed and _touch_index == -1:
			_touch_index = touch.index
			_center = touch.position
			_knob = touch.position
			accept_event()
		elif not touch.pressed and touch.index == _touch_index:
			_release()
			accept_event()
	elif event is InputEventScreenDrag:
		var drag := event as InputEventScreenDrag
		if drag.index == _touch_index:
			output = compute_output(_center, drag.position, radius, dead_zone)
			_knob = _center + output * radius
			queue_redraw()
			accept_event()


func _release() -> void:
	_touch_index = -1
	output = Vector2.ZERO
	queue_redraw()


func _draw() -> void:
	if _touch_index == -1:
		var idle_center := Vector2(radius + 40.0, size.y - radius - 40.0)
		draw_circle(idle_center, radius, Color(1, 1, 1, 0.12))
		draw_arc(idle_center, radius, 0.0, TAU, 64, Color(1, 1, 1, 0.55), 3.0, true)
		draw_circle(idle_center, radius * 0.42, Color(1, 0.98, 0.93, 0.7))
		return
	draw_circle(_center, radius, Color(1, 1, 1, 0.16))
	draw_arc(_center, radius, 0.0, TAU, 64, Color(1, 1, 1, 0.75), 3.0, true)
	draw_circle(_knob, radius * 0.42, Color(1, 0.98, 0.93, 0.92))
