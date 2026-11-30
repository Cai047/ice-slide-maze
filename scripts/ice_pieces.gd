extends Node2D

const INK := Color("#20384a")
const FEATHER := Color("#335569")
const CREAM := Color("#fff5db")
const GOLD := Color("#efac56")
const SALMON := Color("#ed8463")


static func draw_penguin(canvas: CanvasItem, center: Vector2, cell: float, facing: Vector2, skating: bool) -> void:
	var unit := cell / 64.0
	var lean := 3.0 if skating else 1.0
	var body := center + Vector2(facing.x * lean, -1.0) * unit
	var head := body + Vector2(facing.x * 2.5, -8.0 + facing.y) * unit
	var shadow := center + Vector2(0, 17) * unit
	_oval(canvas, shadow, Vector2(18, 4) * unit, Color("#477a893d"))

	for side in [-1.0, 1.0]:
		var foot := body + Vector2(side * 7.0, 15.0) * unit
		_oval(canvas, foot, Vector2(7.0, 3.0) * unit, GOLD, side * 0.17)
		var wing := body + Vector2(side * 14.0, 3.0) * unit
		var wing_angle: float = side * (-0.82 if skating else -0.36)
		_oval(canvas, wing, Vector2(4, 9) * unit, INK, wing_angle)

	_oval(canvas, body, Vector2(15.5, 17) * unit, INK)
	_oval(canvas, body + Vector2(facing.x * 1.5, 5) * unit, Vector2(11.5, 10.5) * unit, CREAM)
	_oval(canvas, head, Vector2(14, 12.5) * unit, INK)
	_oval(canvas, head + Vector2(-3, -8) * unit, Vector2(7, 2) * unit, FEATHER, -0.17)
	var face := head + Vector2(facing.x * 2, 2.5) * unit
	for side in [-1.0, 1.0]:
		var cheek := face + Vector2(side * 4.5, 0.0) * unit
		_oval(canvas, cheek, Vector2(6, 6.5) * unit, CREAM)
		var eye := cheek + Vector2(facing.x * 1.4, -1.6) * unit
		canvas.draw_circle(eye, 1.65 * unit, INK, true, -1.0, true)
	_polygon(canvas, face, unit, [Vector2(-3.1, 1), Vector2(3.1, 1), Vector2(0, 5)], GOLD)


static func draw_fish(canvas: CanvasItem, center: Vector2, cell: float) -> void:
	var unit := cell / 64.0
	var ochre := Color("#a95337")
	canvas.draw_arc(center, 22 * unit, 0, TAU, 64, Color("#a96b414d"), 1.4 * unit, true)
	_polygon(canvas, center, unit, [Vector2(-8, 1), Vector2(-17, -6), Vector2(-16, 8)], ochre)
	_polygon(canvas, center, unit, [Vector2(-9, 1), Vector2(-15, -3), Vector2(-15, 5)], GOLD)
	_polygon(canvas, center, unit, [Vector2(-4, -4), Vector2(-2, -10), Vector2(6, -5)], ochre)
	var body := center + Vector2(2, 0) * unit
	_oval(canvas, body, Vector2(12.5, 7.5) * unit, ochre)
	_oval(canvas, body, Vector2(11.2, 6.2) * unit, SALMON)
	_polygon(canvas, center, unit, [Vector2(2, 1), Vector2(-4, 5), Vector2(-2, 0)], GOLD)
	canvas.draw_arc(center + Vector2(9, 0) * unit, 4.0 * unit, 2.2, 4.25, 12, ochre, 1.3 * unit, true)
	canvas.draw_circle(center + Vector2(10, -1.5) * unit, 1.6 * unit, INK, true, -1.0, true)


static func _oval(canvas: CanvasItem, center: Vector2, radii: Vector2, color: Color, angle := 0.0) -> void:
	var vertices := PackedVector2Array()
	for step in range(32):
		var point := Vector2.from_angle(TAU * step / 32.0) * radii
		vertices.append(center + point.rotated(angle))
	canvas.draw_colored_polygon(vertices, color)


static func _polygon(canvas: CanvasItem, center: Vector2, unit: float, points: Array[Vector2], color: Color) -> void:
	var vertices := PackedVector2Array()
	for point in points:
		vertices.append(center + point * unit)
	canvas.draw_colored_polygon(vertices, color)
