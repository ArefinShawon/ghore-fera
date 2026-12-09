class_name ChoreIcon
extends Control
## Round HUD badge for one chore, drawn in code. A green tick when done.

const SIZE := 56.0

var chore_id := ""
var done := false:
	set(v):
		done = v
		queue_redraw()


func _init(id: String = "") -> void:
	chore_id = id
	custom_minimum_size = Vector2(SIZE, SIZE)
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _ready() -> void:
	tooltip_text = ChoreBook.info(chore_id).get("title", "")


func _draw() -> void:
	var c := Vector2(SIZE, SIZE) / 2.0
	var r := SIZE / 2.0
	draw_circle(c + Vector2(0, 3), r - 2, Color(0.24, 0.16, 0.04, 0.18))
	draw_circle(c, r - 2, Color(1, 0.98, 0.93, 0.94))
	var a := 0.45 if done else 1.0
	match chore_id:
		"feed_chickens":
			_draw_bowl(c, a)
		"water_plants":
			_draw_drop(c, a)
		"catch_fish":
			_draw_fish(c, a)
		"harvest_rice":
			_draw_sheaf(c, a)
	if done:
		var b := c + Vector2(r * 0.55, r * 0.55)
		draw_circle(b, 12, UiTheme.LEAF)
		draw_polyline(
			PackedVector2Array([b + Vector2(-6, 0), b + Vector2(-2, 4), b + Vector2(6, -5)]),
			Color.WHITE,
			3.0,
			true
		)


func _draw_bowl(c: Vector2, a: float) -> void:
	for p: Vector2 in [Vector2(-7, -6), Vector2(0, -10), Vector2(7, -5), Vector2(-2, -3)]:
		draw_circle(c + p, 3.2, Color(0.91, 0.77, 0.35, a))
	var pts := PackedVector2Array()
	for i in 13:
		var t := PI * i / 12.0
		pts.append(c + Vector2(cos(t) * -14.0, sin(t) * 11.0))
	draw_colored_polygon(pts, Color(0.6, 0.41, 0.23, a))


func _draw_drop(c: Vector2, a: float) -> void:
	var pts := PackedVector2Array([c + Vector2(0, -16)])
	for i in 17:
		var t := PI * i / 16.0
		pts.append(c + Vector2(cos(t) * 10.0, 4.0 + sin(t) * 10.0))
	draw_colored_polygon(pts, Color(0.3, 0.62, 0.85, a))
	draw_circle(c + Vector2(-4, 4), 2.5, Color(1, 1, 1, 0.7 * a))


func _draw_fish(c: Vector2, a: float) -> void:
	var col := Color(0.42, 0.55, 0.62, a)
	var body := PackedVector2Array()
	for i in 20:
		var t := TAU * i / 20.0
		body.append(c + Vector2(cos(t) * 13.0 - 3.0, sin(t) * 7.0))
	draw_colored_polygon(body, col)
	draw_colored_polygon(
		PackedVector2Array([c + Vector2(8, 0), c + Vector2(17, -8), c + Vector2(17, 8)]), col
	)
	draw_circle(c + Vector2(-10, -2), 1.8, Color(1, 1, 1, a))


func _draw_sheaf(c: Vector2, a: float) -> void:
	var gold := Color(0.85, 0.66, 0.2, a)
	for k in 5:
		var lean := (k - 2) * 4.0
		draw_line(c + Vector2(lean * 0.3, 12), c + Vector2(lean, -12), gold, 2.4, true)
		draw_circle(c + Vector2(lean, -13), 2.6, gold)
	draw_line(c + Vector2(-6, 5), c + Vector2(6, 5), Color(0.55, 0.38, 0.2, a), 2.6, true)
