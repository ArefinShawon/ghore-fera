class_name Hud
extends Control
## In-world HUD: place and time chip, coins, today's chores, settings,
## joystick, action button and dialogue box.

const COIN := Color("e9b949")

var joystick: TouchJoystick
var action_button: ActionButton
var dialogue: DialogueBox
var overlay: DebugOverlay
var coins := 0

var _time_label: Label
var _coin_label: Label
var _coin_chip: PanelContainer
var _chores: HBoxContainer
var _icons: Dictionary = {}
var _veil: ColorRect
var _veil_label: Label


func _ready() -> void:
	set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	joystick = TouchJoystick.new()
	joystick.anchor_right = 0.45
	joystick.anchor_bottom = 1.0
	joystick.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(joystick)

	_build_place_chip()
	_build_coin_chip()
	_build_chores()
	_build_gear()

	if OS.is_debug_build():
		overlay = DebugOverlay.new()
		overlay.position = Vector2(20, 84)
		add_child(overlay)

	action_button = ActionButton.new()
	add_child(action_button)
	dialogue = DialogueBox.new()
	add_child(dialogue)
	_build_veil()


func set_time(day: int, period_key: String, clock: String) -> void:
	_time_label.text = (
		"%s  ·  %s  %s" % [tr("HUD_DAY") % Lang.num(day), tr(period_key), Lang.num(clock)]
	)


func set_coins(value: int) -> void:
	coins = value
	_coin_label.text = Lang.num(value)


## Show today's chores; hidden until Nani hands them out.
func show_chores(book: ChoreBook) -> void:
	_chores.visible = book.assigned
	for id: String in _icons:
		(_icons[id] as ChoreIcon).done = book.is_done(id)


## "+10" flies from a screen point to the coin chip, then the count ticks up.
func fly_reward(from: Vector2, amount: int, new_total: int) -> void:
	var tag := Label.new()
	tag.text = "+" + Lang.num(amount)
	tag.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	tag.add_theme_font_override("font", UiTheme.BOLD)
	tag.add_theme_font_size_override("font_size", 34)
	tag.add_theme_color_override("font_color", COIN)
	tag.add_theme_color_override("font_outline_color", Color("5a3a10"))
	tag.add_theme_constant_override("outline_size", 8)
	tag.position = from
	add_child(tag)
	var target := _coin_chip.get_global_rect().get_center() - Vector2(20, 24)
	var tw := create_tween()
	tw.tween_property(tag, "position", from + Vector2(0, -50), 0.35).set_ease(Tween.EASE_OUT)
	tw.tween_property(tag, "position", target, 0.55).set_trans(Tween.TRANS_QUAD).set_ease(
		Tween.EASE_IN
	)
	tw.tween_callback(tag.queue_free)
	tw.tween_callback(set_coins.bind(new_total))
	tw.tween_property(_coin_chip, "scale", Vector2(1.15, 1.15), 0.08)
	tw.tween_property(_coin_chip, "scale", Vector2.ONE, 0.15)


func _build_place_chip() -> void:
	var chip := PanelContainer.new()
	chip.add_theme_stylebox_override("panel", chip_box())
	chip.anchor_left = 1.0
	chip.anchor_right = 1.0
	chip.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	chip.offset_right = -84
	chip.offset_top = 16
	add_child(chip)
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", -4)
	chip.add_child(col)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	row.alignment = BoxContainer.ALIGNMENT_END
	col.add_child(row)
	for key in ["PLACE_COURTYARD", "·", "SEASON_SHOROT"]:
		var l := Label.new()
		l.text = key
		l.add_theme_font_override("font", UiTheme.BOLD)
		l.add_theme_font_size_override("font_size", 24)
		row.add_child(l)
	_time_label = Label.new()
	_time_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_time_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_time_label.add_theme_font_override("font", UiTheme.SEMIBOLD)
	_time_label.add_theme_font_size_override("font_size", 19)
	_time_label.add_theme_color_override("font_color", UiTheme.INK_SOFT)
	col.add_child(_time_label)


func _build_coin_chip() -> void:
	_coin_chip = PanelContainer.new()
	_coin_chip.add_theme_stylebox_override("panel", chip_box())
	_coin_chip.position = Vector2(16, 16)
	_coin_chip.pivot_offset = Vector2(50, 26)
	add_child(_coin_chip)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_coin_chip.add_child(row)
	var icon := TextureRect.new()
	icon.texture = _coin_texture()
	icon.stretch_mode = TextureRect.STRETCH_KEEP_CENTERED
	row.add_child(icon)
	_coin_label = Label.new()
	_coin_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_coin_label.add_theme_font_override("font", UiTheme.BOLD)
	_coin_label.add_theme_font_size_override("font_size", 26)
	_coin_label.custom_minimum_size.x = 36
	row.add_child(_coin_label)
	set_coins(coins)


func _build_chores() -> void:
	_chores = HBoxContainer.new()
	_chores.add_theme_constant_override("separation", 10)
	_chores.anchor_left = 1.0
	_chores.anchor_right = 1.0
	_chores.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_chores.offset_right = -84
	_chores.offset_top = 100
	_chores.visible = false
	add_child(_chores)
	for id in ChoreBook.ids():
		var icon := ChoreIcon.new(id)
		_chores.add_child(icon)
		_icons[id] = icon


func _build_gear() -> void:
	var gear := Button.new()
	gear.icon = _gear_icon()
	gear.anchor_left = 1.0
	gear.anchor_right = 1.0
	gear.offset_left = -72
	gear.offset_right = -16
	gear.offset_top = 14
	gear.offset_bottom = 70
	gear.focus_mode = Control.FOCUS_NONE
	for s in ["normal", "hover", "pressed"]:
		gear.add_theme_stylebox_override(s, chip_box(28))
	gear.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	gear.pressed.connect(func() -> void: add_child(SettingsPanel.new()))
	add_child(gear)


## Fade to black, run `midway` (state changes, lighting reset), show `caption`,
## then fade back in. `done` runs once the screen is clear again.
func fade_through(midway: Callable, caption: String, done := Callable()) -> void:
	_veil_label.text = caption
	_veil.visible = true
	var tw := create_tween()
	tw.tween_property(_veil, "modulate:a", 1.0, 1.0)
	tw.tween_callback(midway)
	tw.tween_interval(1.2)
	tw.tween_property(_veil, "modulate:a", 0.0, 1.0)
	tw.tween_callback(func() -> void: _veil.visible = false)
	if done.is_valid():
		tw.tween_callback(done)


func _build_veil() -> void:
	_veil = ColorRect.new()
	_veil.color = Color("1d1409")
	_veil.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_veil.mouse_filter = Control.MOUSE_FILTER_STOP
	_veil.modulate.a = 0.0
	_veil.visible = false
	add_child(_veil)
	_veil_label = Label.new()
	_veil_label.auto_translate_mode = Node.AUTO_TRANSLATE_MODE_DISABLED
	_veil_label.set_anchors_and_offsets_preset(PRESET_FULL_RECT)
	_veil_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_veil_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_veil_label.add_theme_font_override("font", UiTheme.BOLD)
	_veil_label.add_theme_font_size_override("font_size", 56)
	_veil_label.add_theme_color_override("font_color", Color("fff6e4"))
	_veil.add_child(_veil_label)


static func chip_box(radius := 22) -> StyleBoxFlat:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(1, 0.98, 0.93, 0.92)
	bg.set_corner_radius_all(radius)
	bg.content_margin_left = 18
	bg.content_margin_right = 18
	bg.content_margin_top = 4
	bg.content_margin_bottom = 6
	bg.shadow_color = Color(0.24, 0.16, 0.04, 0.18)
	bg.shadow_size = 6
	return bg


func _coin_texture() -> ImageTexture:
	var size := 30
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size, size) / 2.0
	for y in size:
		for x in size:
			var d := (Vector2(x + 0.5, y + 0.5) - c).length()
			if d <= 13.5:
				var col := COIN.darkened(0.25) if d > 11.0 else COIN
				if d < 8.0 and d > 6.0:
					col = COIN.lightened(0.3)
				col.a = clampf(13.5 - d, 0.0, 1.0)
				img.set_pixel(x, y, col)
	return ImageTexture.create_from_image(img)


func _gear_icon() -> ImageTexture:
	var size := 32
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	var c := Vector2(size, size) / 2.0
	for y in size:
		for x in size:
			var p := Vector2(x + 0.5, y + 0.5) - c
			var a := atan2(p.y, p.x)
			var outer := 12.5 if fmod(a + TAU, TAU / 8.0) < TAU / 16.0 else 10.0
			var d := p.length()
			if d <= outer and d >= 4.5:
				img.set_pixel(x, y, UiTheme.INK)
	return ImageTexture.create_from_image(img)
