class_name GameSettings
extends RefCounted
## Player settings, stored apart from the game save so a new game keeps them.

const VERSION := 1
const LANGUAGES := ["bn", "en"]
const TEXT_SCALES := [1.0, 1.15, 1.3]

var language := "bn"
var music_volume := 0.8
var sfx_volume := 0.9
var quality := Quality.Preset.BALANCED
var haptics := true
var text_scale := 1.0


static func load_from(path: String) -> GameSettings:
	var d := JsonStore.read(path)
	if d.has(JsonStore.CORRUPT_KEY):
		JsonStore.backup_corrupt(path)
		d = {}
	return from_dict(migrate(d))


static func migrate(d: Dictionary) -> Dictionary:
	# Version 1 is the first format. Add steps here when the format changes.
	return d


static func from_dict(d: Dictionary) -> GameSettings:
	var s := GameSettings.new()
	var lang := str(d.get("language", s.language))
	s.language = lang if lang in LANGUAGES else "bn"
	s.music_volume = clampf(float(d.get("music_volume", s.music_volume)), 0.0, 1.0)
	s.sfx_volume = clampf(float(d.get("sfx_volume", s.sfx_volume)), 0.0, 1.0)
	var q := int(d.get("quality", s.quality))
	s.quality = q if q in Quality.Preset.values() else Quality.Preset.BALANCED
	s.haptics = bool(d.get("haptics", s.haptics))
	var ts := float(d.get("text_scale", s.text_scale))
	s.text_scale = ts if ts in TEXT_SCALES else 1.0
	return s


func to_dict() -> Dictionary:
	return {
		"version": VERSION,
		"language": language,
		"music_volume": music_volume,
		"sfx_volume": sfx_volume,
		"quality": quality,
		"haptics": haptics,
		"text_scale": text_scale,
	}


func save_to(path: String) -> bool:
	return JsonStore.write(path, to_dict())


## Applies everything that doesn't need a 3D scene. Quality is applied by the world scene.
func apply(root: Window) -> void:
	TranslationServer.set_locale(language)
	_set_bus("Music", music_volume)
	_set_bus("SFX", sfx_volume)
	root.content_scale_factor = text_scale


func _set_bus(bus_name: String, linear: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx == -1:
		return
	AudioServer.set_bus_mute(idx, linear <= 0.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(linear, 0.0001)))
