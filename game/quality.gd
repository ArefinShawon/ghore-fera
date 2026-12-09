class_name Quality
extends RefCounted
## Quality presets. Values are tuned on the Redmi test (design 8.4).

enum Preset { LOW, BALANCED, HIGH }

const NAMES := {Preset.LOW: "Low", Preset.BALANCED: "Balanced", Preset.HIGH: "High"}

## splits: shadow cascades. Each cascade redraws every shadow caster, so
## Balanced uses two over a shorter range.
const SETTINGS := {
	Preset.LOW:
	{
		"shadows": false,
		"shadow_size": 1024,
		"splits": 1,
		"shadow_distance": 20.0,
		"scale_3d": 0.7,
		"msaa": Viewport.MSAA_DISABLED,
	},
	Preset.BALANCED:
	{
		"shadows": true,
		"shadow_size": 2048,
		"splits": 2,
		"shadow_distance": 28.0,
		"scale_3d": 0.85,
		"msaa": Viewport.MSAA_DISABLED,
	},
	Preset.HIGH:
	{
		"shadows": true,
		"shadow_size": 4096,
		"splits": 4,
		"shadow_distance": 40.0,
		"scale_3d": 1.0,
		"msaa": Viewport.MSAA_2X,
	},
}
const SPLIT_MODES := {
	1: DirectionalLight3D.SHADOW_ORTHOGONAL,
	2: DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS,
	4: DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS,
}


static func apply(preset: Preset, viewport: Viewport, sun: DirectionalLight3D) -> void:
	var s: Dictionary = SETTINGS[preset]
	sun.shadow_enabled = s["shadows"]
	sun.directional_shadow_mode = SPLIT_MODES[s["splits"]]
	sun.directional_shadow_max_distance = s["shadow_distance"]
	RenderingServer.directional_shadow_atlas_set_size(s["shadow_size"], true)
	viewport.scaling_3d_scale = s["scale_3d"]
	viewport.msaa_3d = s["msaa"]
