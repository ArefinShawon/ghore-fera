extends GutTest


func test_merge_combines_parts_with_linear_vertex_colours() -> void:
	var box := BoxMesh.new()
	var red := Color("c8383c")
	var parts := [
		[box, Transform3D(), red],
		[box, Transform3D(Basis.IDENTITY, Vector3(3, 0, 0)), Color.WHITE],
	]
	var merged := Toon.merge(parts)
	var arr := merged.surface_get_arrays(0)
	var per_box: int = box.surface_get_arrays(0)[Mesh.ARRAY_VERTEX].size()
	assert_eq((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size(), per_box * 2)
	var colors: PackedColorArray = arr[Mesh.ARRAY_COLOR]
	# Stored as linear so shaders match the authored colour (mesh colours are 8-bit).
	var want := red.srgb_to_linear()
	assert_almost_eq(colors[0].r, want.r, 0.01)
	assert_almost_eq(colors[0].g, want.g, 0.01)
	assert_almost_eq(colors[0].b, want.b, 0.01)
	assert_eq(colors[per_box], Color.WHITE)


func test_merge_applies_part_transform() -> void:
	var box := BoxMesh.new()
	var merged := Toon.merge([[box, Transform3D(Basis.IDENTITY, Vector3(10, 0, 0)), Color.WHITE]])
	assert_almost_eq(merged.get_aabb().get_center().x, 10.0, 0.01)
