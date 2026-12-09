class_name AudioDirector
extends Node
## Music and ambience that follow the time of day, birds around the player,
## footsteps and UI taps. Silent until the first input: browsers block audio
## before a user gesture, and a quiet start is nicer anyway.

const MUSIC := {
	"morning": preload("res://assets/audio/music_morning.wav"),
	"evening": preload("res://assets/audio/music_evening.wav"),
}
const AMBIENCE := {
	"day": preload("res://assets/audio/amb_day.wav"),
	"evening": preload("res://assets/audio/amb_evening.wav"),
}
const BIRDS: Array[AudioStream] = [
	preload("res://assets/audio/bird_koel.wav"),
	preload("res://assets/audio/bird_chirp_a.wav"),
	preload("res://assets/audio/bird_chirp_b.wav"),
]
const STEPS: Array[AudioStream] = [
	preload("res://assets/audio/step_1.wav"),
	preload("res://assets/audio/step_2.wav"),
	preload("res://assets/audio/step_3.wav"),
]
const UI_TAP := preload("res://assets/audio/ui_tap.wav")
const SFX := {
	"grain_scatter": preload("res://assets/audio/grain_scatter.wav"),
	"water_pour": preload("res://assets/audio/water_pour.wav"),
	"fill_water": preload("res://assets/audio/fill_water.wav"),
	"splash": preload("res://assets/audio/splash.wav"),
	"chime": preload("res://assets/audio/chime.wav"),
	"cluck": preload("res://assets/audio/cluck.wav"),
	"cut_rice": preload("res://assets/audio/cut_rice.wav"),
}
const SFX_VOICES := 4

## Seconds for a full crossfade between tracks.
const CROSSFADE := 4.0
const MUSIC_DB := -6.0
const AMBIENCE_DB := -10.0
const STEP_LENGTH := 0.75
const SILENT_DB := -60.0

var day: DayCycle
var player: Player
var started := false

var _music: Dictionary = {}
var _ambience: Dictionary = {}
var _weights: Dictionary = {}
var _bird_timer := 4.0
var _walked := 0.0
var _last_pos := Vector3.ZERO
var _rng := RandomNumberGenerator.new()
var _bird_player: AudioStreamPlayer3D
var _step_player: AudioStreamPlayer
var _ui_player: AudioStreamPlayer
var _sfx: Array[AudioStreamPlayer] = []
var _next_sfx := 0


## Which music track fits an hour.
static func music_for(hour: float) -> String:
	return "morning" if hour < 16.5 else "evening"


## Which ambience loop fits an hour.
static func ambience_for(hour: float) -> String:
	return "day" if hour < 17.5 else "evening"


## Move a 0..1 fade weight toward its target over `seconds` for a full swing.
static func step_weight(current: float, target: float, delta: float, seconds: float) -> float:
	return move_toward(current, target, delta / seconds)


func _ready() -> void:
	_rng.seed = 3
	for key: String in MUSIC:
		_music[key] = _make_loop(MUSIC[key], "Music")
	for key: String in AMBIENCE:
		_ambience[key] = _make_loop(AMBIENCE[key], "SFX")
	_bird_player = AudioStreamPlayer3D.new()
	_bird_player.bus = "SFX"
	_bird_player.max_distance = 40.0
	_bird_player.unit_size = 6.0
	add_child(_bird_player)
	_step_player = AudioStreamPlayer.new()
	_step_player.bus = "SFX"
	_step_player.volume_db = -14.0
	add_child(_step_player)
	_ui_player = AudioStreamPlayer.new()
	_ui_player.bus = "SFX"
	_ui_player.volume_db = -8.0
	add_child(_ui_player)
	for i in SFX_VOICES:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		p.volume_db = -6.0
		add_child(p)
		_sfx.append(p)


func _make_loop(stream: AudioStream, bus: String) -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.bus = bus
	p.volume_db = SILENT_DB
	add_child(p)
	_weights[p] = 0.0
	return p


## _input, not _unhandled_input: the joystick and buttons accept their events.
func _input(event: InputEvent) -> void:
	if started:
		return
	var pressed: bool = (
		(event is InputEventScreenTouch and event.pressed)
		or (event is InputEventMouseButton and event.pressed)
		or (event is InputEventKey and event.pressed)
	)
	if pressed:
		start()


func start() -> void:
	if started:
		return
	started = true
	for p: AudioStreamPlayer in _weights:
		p.play()
	if player:
		_last_pos = player.global_position


## Target weight (0 or 1) for one of the looping players right now.
func target_for(p: AudioStreamPlayer) -> float:
	var hour := day.hour if day else 9.0
	if p == _music.get(music_for(hour)) or p == _ambience.get(ambience_for(hour)):
		return 1.0
	return 0.0


func weight_of(p: AudioStreamPlayer) -> float:
	return _weights.get(p, 0.0)


func music_player(key: String) -> AudioStreamPlayer:
	return _music[key]


func _process(delta: float) -> void:
	if not started:
		return
	for p: AudioStreamPlayer in _weights:
		var w := step_weight(_weights[p], target_for(p), delta, CROSSFADE)
		_weights[p] = w
		var base := MUSIC_DB if p.bus == "Music" else AMBIENCE_DB
		p.volume_db = base + linear_to_db(maxf(w, 0.001))
	_update_birds(delta)
	_update_steps()


func _update_birds(delta: float) -> void:
	var hour := day.hour if day else 9.0
	if hour >= 17.8 or player == null:
		return
	_bird_timer -= delta
	if _bird_timer > 0.0:
		return
	_bird_timer = _rng.randf_range(5.0, 12.0)
	var angle := _rng.randf_range(0.0, TAU)
	var dist := _rng.randf_range(8.0, 18.0)
	_bird_player.global_position = (
		player.global_position + Vector3(cos(angle) * dist, 5.0, sin(angle) * dist)
	)
	_bird_player.stream = BIRDS[_rng.randi_range(0, BIRDS.size() - 1)]
	_bird_player.pitch_scale = _rng.randf_range(0.94, 1.06)
	_bird_player.play()


func _update_steps() -> void:
	if player == null:
		return
	var pos := player.global_position
	var moved := Vector2(pos.x - _last_pos.x, pos.z - _last_pos.z).length()
	_last_pos = pos
	if player.input_locked or not player.is_on_floor() or player.speed < 0.5:
		return
	_walked += moved
	var stride := STEP_LENGTH * (1.3 if player.speed > Player.WALK_SPEED + 0.5 else 1.0)
	if _walked >= stride:
		_walked = 0.0
		_step_player.stream = STEPS[_rng.randi_range(0, STEPS.size() - 1)]
		_step_player.pitch_scale = _rng.randf_range(0.9, 1.1)
		_step_player.play()


func play_ui() -> void:
	if not started:
		return
	_ui_player.stream = UI_TAP
	_ui_player.pitch_scale = _rng.randf_range(0.97, 1.03)
	_ui_player.play()


## One-shot effect by name (see SFX); round-robins a few voices.
func play_sfx(sfx_name: String) -> void:
	if not started or not SFX.has(sfx_name):
		return
	var p := _sfx[_next_sfx]
	_next_sfx = (_next_sfx + 1) % _sfx.size()
	p.stream = SFX[sfx_name]
	p.pitch_scale = _rng.randf_range(0.96, 1.04)
	p.play()
