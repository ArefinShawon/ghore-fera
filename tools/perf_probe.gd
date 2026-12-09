extends SceneTree
## Prints draw calls, primitives and frame time for each quality preset from a
## few viewpoints in the courtyard. Usage:
##   godot --path . --resolution 1280x720 -s tools/perf_probe.gd [-- compat]

const VIEWS := [
	["spawn", Vector3(0, 0.1, 2), 0.0],
	["pond", Vector3(2, 0.1, 3), -1.25],
	["hens", Vector3(-4.5, 0.1, 0.5), PI],
	["house", Vector3(0, 0.1, 6), 0.0],
]


func _initialize() -> void:
	await process_frame
	var game: Node = root.get_node("/root/Game")
	game.save_path = "user://_perf_save.json"
	game.save = SaveData.new()
	game.save.has_player = true
	var w: Node = load("res://game/spike/spike.tscn").instantiate()
	root.add_child(w)
	var rig: Node3D
	for c in w.get_children():
		if c is CameraRig:
			rig = c
	rig.set_process(false)
	print("renderer: ", RenderingServer.get_current_rendering_method())
	for preset in [Quality.Preset.LOW, Quality.Preset.BALANCED, Quality.Preset.HIGH]:
		Quality.apply(preset, root.get_viewport(), w.sun)
		for v in VIEWS:
			w.player.global_position = v[1]
			rig.global_position = v[1] + Vector3(0, 1.4, 0)
			rig.rotation.y = v[2]
			for i in 20:
				await process_frame
			var t0 := Time.get_ticks_usec()
			var draws := 0
			var prims := 0
			for i in 30:
				await process_frame
				draws += RenderingServer.get_rendering_info(
					RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME
				)
				prims += RenderingServer.get_rendering_info(
					RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME
				)
			var ms := (Time.get_ticks_usec() - t0) / 30000.0
			print(
				(
					"%-9s %-6s draws %4d  prims %7d  %.1f ms"
					% [Quality.NAMES[preset], v[0], draws / 30, prims / 30, ms]
				)
			)
	DirAccess.remove_absolute("user://_perf_save.json")
	quit()
