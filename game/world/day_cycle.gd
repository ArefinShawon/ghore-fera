class_name DayCycle
extends Node
## Time of day for one in-game day (06:00 to 19:00), and the light that goes with it.
## Colours are keyframed for শরৎ (Shorot): clear blue sky, warm sun, soft evening gold.

signal day_ended

const DAY_START := 6.0
const DAY_END := 19.0
## hour, sun colour, sun energy, sky top, sky horizon, ambient colour
const KEYS := [
	[6.0, Color("ffb27a"), 0.35, Color("6f8fc0"), Color("f4c9a0"), Color("8a86b0")],
	[8.0, Color("ffe6c4"), 0.75, Color("4a92d0"), Color("d4e8ee"), Color("a8a4c8")],
	[12.0, Color("fff6e6"), 0.95, Color("3f8fd2"), Color("cfe6ee"), Color("aab0cc")],
	[16.0, Color("ffe8c8"), 0.8, Color("4a8cc8"), Color("e2e4dc"), Color("aaa2c0")],
	[17.8, Color("ffc890"), 0.55, Color("5a80b8"), Color("f6c890"), Color("a88ea8")],
	[19.0, Color("f09a74"), 0.15, Color("3a4a80"), Color("d88a78"), Color("6a6290")],
]

@export var day_seconds := 600.0
@export var hour := 8.5
@export var running := true
## When true the day stops at dusk after emitting day_ended, and waits for
## begin_next_day(), so the caller can fade out instead of snapping to dawn.
@export var hold_at_dusk := false
## Seconds between light updates. Changing sky colours re-bakes sky radiance,
## so don't do it every frame; game time moves ~1 minute per real second.
@export var update_interval := 0.33

var sun: DirectionalLight3D
var env: Environment
var sky_material: ProceduralSkyMaterial
var light_scale := 1.0
var _since_update := INF


static func advance(h: float, delta: float, seconds_per_day: float) -> float:
	return h + delta * (DAY_END - DAY_START) / seconds_per_day


## 0 at sunrise, 1 at the end of the day.
static func progress(h: float) -> float:
	return clampf((h - DAY_START) / (DAY_END - DAY_START), 0.0, 1.0)


## Sun pitch in degrees: low at dawn and dusk, highest at midday.
static func sun_pitch(h: float) -> float:
	return -lerpf(8.0, 62.0, sin(PI * progress(h)))


## Interpolated keyframe row for an hour: [sun colour, energy, sky top, horizon, ambient].
static func sample(h: float) -> Array:
	var hc := clampf(h, KEYS[0][0], KEYS[-1][0])
	for i in KEYS.size() - 1:
		var a: Array = KEYS[i]
		var b: Array = KEYS[i + 1]
		if hc <= b[0]:
			var t := inverse_lerp(a[0], b[0], hc)
			return [
				(a[1] as Color).lerp(b[1], t),
				lerpf(a[2], b[2], t),
				(a[3] as Color).lerp(b[3], t),
				(a[4] as Color).lerp(b[4], t),
				(a[5] as Color).lerp(b[5], t),
			]
	var last: Array = KEYS[-1]
	return [last[1], last[2], last[3], last[4], last[5]]


## Translation key for the part of the day.
static func period_key(h: float) -> String:
	if h < 6.0:
		return "TIME_DAWN"
	if h < 12.0:
		return "TIME_MORNING"
	if h < 15.0:
		return "TIME_NOON"
	if h < 17.5:
		return "TIME_AFTERNOON"
	if h < 19.5:
		return "TIME_EVENING"
	return "TIME_NIGHT"


## 12-hour clock "8:30" (digits localised by the caller).
static func clock(h: float) -> String:
	var total := int(floor(h * 60.0))
	var hh := (total / 60) % 12
	if hh == 0:
		hh = 12
	return "%d:%02d" % [hh, total % 60]


func _process(delta: float) -> void:
	if running:
		hour = advance(hour, delta, day_seconds)
		if hour >= DAY_END:
			if hold_at_dusk:
				hour = DAY_END
				running = false
			else:
				hour = DAY_START
			day_ended.emit()
			_since_update = INF
	_since_update += delta
	if _since_update >= update_interval:
		_since_update = 0.0
		apply()


## Start the next morning after a hold_at_dusk day.
func begin_next_day() -> void:
	hour = DAY_START
	running = true
	_since_update = INF
	apply()


func apply() -> void:
	if sun == null:
		return
	var row := sample(hour)
	sun.rotation_degrees.x = sun_pitch(hour)
	sun.light_color = row[0]
	sun.light_energy = row[1] * light_scale
	if sky_material:
		sky_material.sky_top_color = row[2]
		sky_material.sky_horizon_color = row[3]
		sky_material.ground_horizon_color = row[3]
	if env:
		env.ambient_light_color = row[4]
		env.fog_light_color = row[3]
