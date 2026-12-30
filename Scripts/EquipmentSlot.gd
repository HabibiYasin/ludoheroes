extends Panel

enum State { EMPTY, EQUIPPED, SKILL }
var state := State.EMPTY:
	set(value):
		if state != value:
			state = value
			queue_redraw()

func _init() -> void:
	add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	size = Vector2(108, 108)

func _rim(inset: float, cut: float, top: Color, bottom: Color) -> void:
	var lo := inset
	var hi := size.x - inset
	var points := PackedVector2Array([
		Vector2(lo + cut, lo), Vector2(hi - cut, lo), Vector2(hi, lo + cut),
		Vector2(hi, hi - cut), Vector2(hi - cut, hi), Vector2(lo + cut, hi),
		Vector2(lo, hi - cut), Vector2(lo, lo + cut)])
	draw_polygon(points, PackedColorArray([top, top, top, bottom, bottom, bottom, bottom, top]))

func _draw() -> void:
	var empty := state == State.EMPTY
	var skill := state == State.SKILL
	var light := Color("8293ae") if empty else Color("ffe398")
	var dark := Color("42516c") if empty else Color("995628")
	_rim(0, 15, Color("11192a"), Color("070e20"))
	_rim(2, 14, light, dark)
	_rim(5, 12, Color("281c38") if skill else Color("0b1222"), Color("151f33"))
	_rim(8, 10, Color("352054") if skill else Color("111b30"), Color("683a88") if skill else Color("263953"))
	var center := size * 0.5
	for axis in [Vector2.ONE, Vector2(-1, 1)]:
		for sign_value in [-1, 1]:
			var corner: Vector2 = center + axis * sign_value * 43
			draw_circle(corner, 3.5, dark)
			draw_circle(corner, 2.0, light)
	if empty:
		var ink := Color("536681")
		draw_polyline(PackedVector2Array([Vector2(54,28),Vector2(77,54),Vector2(54,80),Vector2(31,54),Vector2(54,28)]), ink, 2.5, true)
		draw_colored_polygon(PackedVector2Array([Vector2(54,37),Vector2(58,50),Vector2(68,54),Vector2(58,58),Vector2(54,71),Vector2(50,58),Vector2(40,54),Vector2(50,50)]), Color("7185a1"))
