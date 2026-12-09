extends SceneTree
## Renders the boot splash and app icon with the game's own fonts, so Bangla
## shaping is right. Usage: godot --path . --resolution 1280x720 -s tools/make_brand.gd

const CREAM := Color("fdf6e8")
const INK := Color("3b2a1a")
const LEAF := Color("2e8b57")
const ACCENT := Color("d9473f")


func _initialize() -> void:
	await process_frame
	await _render(Vector2i(1280, 720), _splash, "res://assets/brand/splash.png")
	await _render(Vector2i(512, 512), _icon, "res://assets/brand/icon.png")
	quit()


func _render(size: Vector2i, build: Callable, path: String) -> void:
	var vp := SubViewport.new()
	vp.size = size
	vp.transparent_bg = path.ends_with("icon.png")
	vp.render_target_update_mode = SubViewport.UPDATE_ONCE
	root.add_child(vp)
	build.call(vp, Vector2(size))
	for i in 3:
		await process_frame
	await RenderingServer.frame_post_draw
	vp.get_texture().get_image().save_png(ProjectSettings.globalize_path(path))
	print("saved ", path)
	vp.queue_free()


func _label(text: String, font: Font, px: int, color: Color) -> Label:
	var l := Label.new()
	l.text = text
	l.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	l.add_theme_font_override("font", font)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", color)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	return l


func _splash(vp: SubViewport, size: Vector2) -> void:
	var bg := ColorRect.new()
	bg.color = CREAM
	bg.size = size
	vp.add_child(bg)
	var box := VBoxContainer.new()
	box.size = size
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 0)
	vp.add_child(box)
	box.add_child(_label("ঘরে ফেরা", UiTheme.BOLD, 112, INK))
	box.add_child(_label("Ghore Fera", UiTheme.SEMIBOLD, 30, LEAF))


func _icon(vp: SubViewport, size: Vector2) -> void:
	var c := Panel.new()
	c.size = size
	var sb := StyleBoxFlat.new()
	sb.bg_color = LEAF
	sb.set_corner_radius_all(int(size.x * 0.22))
	sb.anti_aliasing = true
	c.add_theme_stylebox_override("panel", sb)
	vp.add_child(c)
	var sun := Panel.new()
	var sun_box := StyleBoxFlat.new()
	sun_box.bg_color = Color("f2c14e")
	sun_box.set_corner_radius_all(80)
	sun.add_theme_stylebox_override("panel", sun_box)
	sun.position = Vector2(300, 70)
	sun.size = Vector2(150, 150)
	vp.add_child(sun)
	var l := _label("ঘ", UiTheme.BOLD, 330, CREAM)
	l.size = size
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.position.y = 20
	vp.add_child(l)
