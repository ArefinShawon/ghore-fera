extends GutTest


func test_main_scene_loads() -> void:
	var scene: PackedScene = load("res://game/main.tscn")
	assert_not_null(scene, "main scene should load")
	var main: Node = scene.instantiate()
	add_child_autofree(main)
	var title: Label = main.get_node("Center/Box/Title")
	assert_eq(title.text, "ঘরে ফেরা")


## Every game and UI script must compile; catches errors in scripts no other test loads.
func test_all_scripts_compile() -> void:
	for dir in ["res://game", "res://ui"]:
		for path in _scripts_in(dir):
			var script: GDScript = load(path)
			assert_true(script != null and script.can_instantiate(), "compiles: " + path)


func _scripts_in(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d in DirAccess.get_directories_at(dir):
		out.append_array(_scripts_in(dir.path_join(d)))
	return out
