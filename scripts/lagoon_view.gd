extends Control

const Pieces = preload("res://scripts/ice_pieces.gd")

var victory := false:
	set(value):
		victory = value
		queue_redraw()


func _draw() -> void:
	# Both postcard illustrations use the same 400 by 370 drawing surface.
	draw_set_transform(Vector2.ZERO, 0.0, size / Vector2(400, 370))
	draw_rect(Rect2(0, 0, 400, 370), Color("#2a5162") if not victory else Color("#dfac91"))
	if victory:
		draw_circle(Vector2(253, 101), 52, Color("#ffe5ad"), true, -1, true)
		for i in 3:
			var wing := Vector2(75 + i * 18, 58 - (i % 2) * 13)
			draw_polyline(PackedVector2Array([wing, wing + Vector2(5, 3), wing + Vector2(11, -1)]),
					Color("#8b6b69"), 1.5, true)
	else:
		draw_circle(Vector2(302, 57), 20, Color("#e1ead7"), true, -1, true)
		for point: Vector2 in [Vector2(42, 52), Vector2(127, 25), Vector2(201, 63), Vector2(353, 84)]:
			draw_line(point - Vector2(3, 0), point + Vector2(3, 0), Color("#b3cdcb"), 1, true)
			draw_line(point - Vector2(0, 3), point + Vector2(0, 3), Color("#b3cdcb"), 1, true)

	_shape("#658f95" if not victory else "#aa9290", [
		Vector2(0, 116), Vector2(39, 100), Vector2(62, 105), Vector2(105, 66), Vector2(135, 98),
		Vector2(162, 86), Vector2(210, 122), Vector2(257, 91), Vector2(269, 95), Vector2(324, 65),
		Vector2(351, 92), Vector2(379, 86), Vector2(400, 98), Vector2(400, 155), Vector2(0, 155)])
	_shape("#a5c3bd" if not victory else "#e1c5ae", [
		Vector2(77, 92), Vector2(105, 66), Vector2(128, 91), Vector2(108, 82), Vector2(100, 85), Vector2(99, 81)])
	_shape("#a5c3bd" if not victory else "#e1c5ae", [
		Vector2(293, 83), Vector2(324, 65), Vector2(347, 88), Vector2(325, 77), Vector2(315, 81), Vector2(316, 75)])
	_shape("#44747d", [
		Vector2(0, 107), Vector2(37, 110), Vector2(87, 129), Vector2(132, 114), Vector2(150, 118),
		Vector2(177, 110), Vector2(231, 134), Vector2(275, 119), Vector2(306, 129),
		Vector2(357, 105), Vector2(381, 110), Vector2(400, 104), Vector2(400, 153), Vector2(0, 153)])
	draw_rect(Rect2(0, 146, 400, 224), Color("#245565"))
	for i in 19:
		var x := 8 + (i * 79) % 354
		var y := 151 + (i * 37) % 211
		draw_line(Vector2(x, y), Vector2(x + 8 + (i * 9) % 20, y), Color("#51818a"), 1, true)

	# The dark face under the snowy shelf gives the floe its thickness.
	_shape("#397889", [Vector2(22, 247), Vector2(57, 204), Vector2(311, 196), Vector2(377, 222),
		Vector2(365, 258), Vector2(317, 285), Vector2(112, 311), Vector2(48, 288)])
	_shape("#70acb5", [Vector2(22, 245), Vector2(60, 204), Vector2(313, 194), Vector2(376, 220),
		Vector2(364, 244), Vector2(311, 273), Vector2(112, 300), Vector2(47, 279)])
	_shape("#d5e9df", [Vector2(22, 244), Vector2(59, 201), Vector2(139, 177), Vector2(246, 181),
		Vector2(308, 190), Vector2(376, 218), Vector2(358, 234), Vector2(310, 257),
		Vector2(109, 285), Vector2(47, 266)])
	_shape("#abcfcb", [Vector2(110, 285), Vector2(151, 262), Vector2(169, 260), Vector2(156, 264), Vector2(138, 282)])
	_shape("#abcfcb", [Vector2(308, 190), Vector2(290, 205), Vector2(266, 206), Vector2(289, 202), Vector2(301, 189)])
	_shape("#8cbbc0", [Vector2(17, 323), Vector2(44, 313), Vector2(69, 320), Vector2(49, 332), Vector2(29, 333)])
	_shape("#d3e5dc", [Vector2(17, 322), Vector2(43, 310), Vector2(69, 318), Vector2(48, 326), Vector2(29, 328)])
	_shape("#92bdbe", [Vector2(310, 317), Vector2(333, 305), Vector2(371, 307), Vector2(380, 313), Vector2(346, 322)])

	if victory:
		Pieces.draw_penguin(self, Vector2(194, 204), 187, Vector2.RIGHT, false)
		Pieces.draw_fish(self, Vector2(243, 209), 93)
		for angle in [-1.12, -0.8, -0.48]:
			var ray := Vector2.from_angle(angle)
			draw_line(Vector2(243, 209) + ray * 36, Vector2(243, 209) + ray * 45, Color("#e4ad53"), 2, true)
	else:
		for i in 2:
			var at := Vector2(59, 245 + i * 6)
			draw_polyline(PackedVector2Array([at, at + Vector2(36, -5), at + Vector2(68, -6)]),
					Color("#8abcbc"), 2, true)
		Pieces.draw_fish(self, Vector2(289, 214), 89)
		Pieces.draw_penguin(self, Vector2(165, 199), 158, Vector2.RIGHT, true)


func _shape(hex: String, vertices: Array[Vector2]) -> void:
	draw_colored_polygon(PackedVector2Array(vertices), Color(hex))
