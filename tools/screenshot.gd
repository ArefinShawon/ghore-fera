extends SceneTree
## Renders a scene and saves a PNG, then quits.
## Usage: godot --path . -s tools/screenshot.gd -- <scene_path> <out_png> [frames]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var scene_path: String = args[0] if args.size() > 0 else "res://game/main.tscn"
	var out_png: String = args[1] if args.size() > 1 else "user://screenshot.png"
	var frames: int = int(args[2]) if args.size() > 2 else 10
	var scene: PackedScene = load(scene_path)
	root.add_child(scene.instantiate())
	for i in frames:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_viewport().get_texture().get_image()
	img.save_png(out_png)
	print("saved ", out_png)
	quit()
