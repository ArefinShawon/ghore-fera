class_name Quality
extends RefCounted
## Quality presets. Values are tuned on the Redmi test (design 8.4).

enum Preset { LOW, BALANCED, HIGH }

const NAMES := {Preset.LOW: "Low", Preset.BALANCED: "Balanced", Preset.HIGH: "High"}

const SETTINGS := {
	Preset.LOW:
	{"shadows": false, "shadow_size": 1024, "scale_3d": 0.7, "msaa": Viewport.MSAA_DISABLED},
	Preset.BALANCED:
	{"shadows": true, "shadow_size": 2048, "scale_3d": 0.85, "msaa": Viewport.MSAA_DISABLED},
	Preset.HIGH: {"shadows": true, "shadow_size": 4096, "scale_3d": 1.0, "msaa": Viewport.MSAA_2X},
}


static func apply(preset: Preset, viewport: Viewport, sun: DirectionalLight3D) -> void:
	var s: Dictionary = SETTINGS[preset]
	sun.shadow_enabled = s["shadows"]
	RenderingServer.directional_shadow_atlas_set_size(s["shadow_size"], true)
	viewport.scaling_3d_scale = s["scale_3d"]
	viewport.msaa_3d = s["msaa"]
