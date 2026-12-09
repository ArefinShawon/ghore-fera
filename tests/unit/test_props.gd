extends GutTest


func test_size_of_matches_requested_height() -> void:
	for model in ["palm", "tree_round", "bushes", "fence_rail"]:
		assert_almost_eq(Props.size_of(model, 2.5).y, 2.5, 0.001, model)


func test_spawn_stands_on_ground() -> void:
	var prop := Props.spawn("palm", 8.0)
	add_child_autofree(prop)
	var low := INF
	for mi: MeshInstance3D in prop.find_children("*", "MeshInstance3D", true, false):
		var box := mi.global_transform * mi.mesh.get_aabb()
		low = minf(low, box.position.y)
	assert_almost_eq(low, 0.0, 0.01)


func test_spawn_uses_toon_materials() -> void:
	var prop := Props.spawn("tree_round", 6.0, 0.03)
	add_child_autofree(prop)
	for mi: MeshInstance3D in prop.find_children("*", "MeshInstance3D", true, false):
		for i in mi.mesh.get_surface_count():
			var mat := mi.get_surface_override_material(i) as ShaderMaterial
			assert_not_null(mat)
			assert_eq(mat.shader, Toon.TOON_SHADER)


func test_scatter_makes_one_instance_per_placement() -> void:
	var spots: Array[Transform3D] = [Transform3D(), Transform3D(Basis(), Vector3(3, 0, 0))]
	var group := Props.scatter("bushes", 1.0, spots)
	add_child_autofree(group)
	var mmis := group.find_children("*", "MultiMeshInstance3D", true, false)
	assert_gt(mmis.size(), 0)
	for mmi: MultiMeshInstance3D in mmis:
		assert_eq(mmi.multimesh.instance_count, 2)
