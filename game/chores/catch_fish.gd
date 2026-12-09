class_name CatchFish
extends Chore
## At the ghat: cast, wait for the float to bob, tap in time. A tap too early
## or a missed bite just means wait again; there is no failing.

enum State { IDLE, WAITING, BITE, CAUGHT }

const GHAT := Vector3(5.3, 0.3, 5.0)
const FLOAT_AT := Vector3(8.2, 0.07, 5.0)
const BITE_WINDOW := 1.1
const LEAVE_DISTANCE := 3.0

var state := State.IDLE
var spot: Interactable
var _timer := 0.0
var _float: Node3D
var _line: MeshInstance3D
var _line_mesh: ImmediateMesh
var _rng := RandomNumberGenerator.new()
var _t := 0.0


static func wait_time(rng: RandomNumberGenerator) -> float:
	return rng.randf_range(2.0, 4.5)


func _ready() -> void:
	chore_id = "catch_fish"
	_rng.seed = 9
	spot = make_interactable("ACTION_FISH", GHAT, 1.8)
	spot.interacted.connect(_on_tap)
	_float = Node3D.new()
	part(_float, _ball(0.06), Vector3(0, 0.03, 0), Color("e8e2d4"), 0.006)
	part(_float, _ball(0.045), Vector3(0, 0.09, 0), Color("d23a2e"), 0.006)
	_float.position = FLOAT_AT
	_float.visible = false
	add_child(_float)
	_line_mesh = ImmediateMesh.new()
	_line = MeshInstance3D.new()
	_line.mesh = _line_mesh
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.albedo_color = Color(0.95, 0.95, 0.9, 0.8)
	_line.material_override = m
	add_child(_line)


func _process(delta: float) -> void:
	_t += delta
	spot.enabled = is_active() and player != null and player.held == null
	if state == State.IDLE or state == State.CAUGHT:
		return
	if player.global_position.distance_to(GHAT) > LEAVE_DISTANCE:
		_reset()
		return
	_timer -= delta
	match state:
		State.WAITING:
			_float.position.y = FLOAT_AT.y + sin(_t * 2.0) * 0.01
			if _timer <= 0.0:
				state = State.BITE
				_timer = BITE_WINDOW
				sfx("splash")
				Game.vibrate(60)
		State.BITE:
			_float.position.y = FLOAT_AT.y - absf(sin(_t * 14.0)) * 0.07
			if _timer <= 0.0:
				_wait()
	_draw_line()


func _on_tap(_p: Player) -> void:
	match state:
		State.IDLE:
			_float.visible = true
			_float.position = FLOAT_AT
			spot.action_key = "ACTION_PULL"
			sfx("splash")
			_wait()
		State.WAITING:
			# Too early: the fish got shy. Wait again.
			_float.position.y = FLOAT_AT.y - 0.03
			_wait()
		State.BITE:
			_catch()


func _wait() -> void:
	state = State.WAITING
	_timer = wait_time(_rng)


func _catch() -> void:
	state = State.CAUGHT
	sfx("splash")
	var fish := _build_fish()
	add_child(fish)
	fish.global_position = FLOAT_AT
	var hand := player.global_position + Vector3(0, 1.0, 0)
	var tw := create_tween()
	tw.tween_method(
		func(t: float) -> void:
			fish.global_position = FLOAT_AT.lerp(hand, t) + Vector3(0, sin(t * PI) * 1.4, 0)
			fish.rotation.z = t * TAU,
		0.0,
		1.0,
		0.9
	)
	tw.tween_callback(fish.queue_free)
	tw.tween_callback(_reset)
	tw.tween_callback(finish)


func _reset() -> void:
	state = State.IDLE
	spot.action_key = "ACTION_FISH"
	_float.visible = false
	_line_mesh.clear_surfaces()


func _draw_line() -> void:
	_line_mesh.clear_surfaces()
	var hand := player.global_position + Vector3(0, 1.1, 0) + player.model.global_basis.z * 0.3
	var tip := hand + player.model.global_basis.z * 1.2 + Vector3(0, 0.6, 0)
	_line_mesh.surface_begin(Mesh.PRIMITIVE_LINES)
	_line_mesh.surface_add_vertex(hand)
	_line_mesh.surface_add_vertex(tip)
	_line_mesh.surface_add_vertex(tip)
	_line_mesh.surface_add_vertex(_float.global_position + Vector3(0, 0.1, 0))
	_line_mesh.surface_end()


func _build_fish() -> Node3D:
	var f := Node3D.new()
	var body := part(f, _ball(0.12), Vector3.ZERO, Color("b9c4c8"), 0.006)
	body.scale = Vector3(0.5, 0.6, 1.4)
	var tail := part(f, _ball(0.07), Vector3(0, 0, -0.17), Color("8e9ca2"), 0.006)
	tail.scale = Vector3(0.2, 1.0, 0.6)
	return f


static func _ball(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 10
	s.rings = 5
	return s
