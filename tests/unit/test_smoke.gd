extends GutTest


func test_main_scene_loads() -> void:
	var scene: PackedScene = load("res://game/main.tscn")
	assert_not_null(scene, "main scene should load")
	var main: Node = scene.instantiate()
	add_child_autofree(main)
	var title: Label = main.get_node("Center/Box/Title")
	assert_eq(title.text, "ঘরে ফেরা")
