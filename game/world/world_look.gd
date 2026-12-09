class_name WorldLook
extends RefCounted
## Sky, sun and fog for the outdoor scenes, plus a DayCycle that drives them.

## The Compatibility renderer (web) lights brighter than Mobile; even it out.
const COMPAT_LIGHT_SCALE := 0.6


## Adds a WorldEnvironment, a sun and a DayCycle (at `hour`) under `parent`.
static func build(parent: Node, hour: float) -> DayCycle:
	var env := Environment.new()
	var sky_mat := ProceduralSkyMaterial.new()
	sky_mat.ground_bottom_color = Color("8dbb5a")
	var sky := Sky.new()
	sky.sky_material = sky_mat
	env.background_mode = Environment.BG_SKY
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_energy = 0.42
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_density = 0.003
	env.fog_sky_affect = 0.2
	var world_env := WorldEnvironment.new()
	world_env.environment = env
	parent.add_child(world_env)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-48, -35, 0)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 40.0
	parent.add_child(sun)

	var day := DayCycle.new()
	day.sun = sun
	day.env = env
	day.sky_material = sky_mat
	day.hour = hour
	if RenderingServer.get_current_rendering_method() == "gl_compatibility":
		day.light_scale = COMPAT_LIGHT_SCALE
		env.ambient_light_energy *= COMPAT_LIGHT_SCALE
	parent.add_child(day)
	day.apply()
	return day
