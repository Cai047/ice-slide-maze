extends Node2D

const Pieces = preload("res://scripts/ice_pieces.gd")
const Board = preload("res://scripts/ice_board.gd")
const MAT := Rect2(42, 144, 515, 472)
const WATER := Color("#173d48")
const ICE := Color("#d0ece6")
const ICE_ALT := Color("#cbe7e3")
const ROCK := Color("#487783")
const ROCK_EDGE := Color("#355e6c")

var board: Board
var facing := Vector2.DOWN
var skating := false
var penguin_position := Vector2.ZERO:
	set(value):
		penguin_position = value
		queue_redraw()


func _draw() -> void:
	draw_rect(MAT, WATER)
	draw_rect(MAT, Color("#35616a"), false, 1)
	# The ripples frame the sheet of ice and stay outside the playable cells.
	for row in 9:
		for column in 6:
			var point := MAT.position + Vector2(18 + 81 * column + 10 * (row % 2), 22 + row * 52)
			draw_polyline(PackedVector2Array([point, point + Vector2(5, -1),
				point + Vector2(10, 1), point + Vector2(16, 0)]), Color("#24505b"), 1, true)
	if not board:
		return
	var size_in_tiles := Vector2(board.rows[0].length(), board.rows.size())
	var tile_size := floorf(minf(66, minf((MAT.size.x - 42) / size_in_tiles.x,
			(MAT.size.y - 38) / size_in_tiles.y)))
	var origin := (MAT.get_center() - size_in_tiles * tile_size / 2).floor()
	for y in board.rows.size():
		for x in board.rows[y].length():
			var square := Rect2(origin + Vector2(x, y) * tile_size, Vector2.ONE * tile_size)
			if board.is_wall(Vector2i(x, y)):
				_draw_wall(square, x, y)
			else:
				_draw_ice(square, x, y)
	var half := Vector2(0.5, 0.5)
	Pieces.draw_fish(self, origin + (Vector2(board.goal) + half) * tile_size, tile_size)
	Pieces.draw_penguin(self, origin + (penguin_position + half) * tile_size, tile_size, facing, skating)


func _draw_wall(square: Rect2, x: int, y: int) -> void:
	var p := square.position
	var s := square.size.x
	draw_rect(square, ROCK_EDGE)
	draw_rect(Rect2(p + Vector2(1, 0), Vector2(s - 2, s - 5)), ROCK)
	# A broken snowy lip makes the rocks read as raised above the ice.
	var notch := 0.18 + 0.13 * ((x + 2 * y) % 4)
	draw_colored_polygon(PackedVector2Array([p, p + Vector2(s, 0), p + Vector2(s, s * 0.10),
		p + Vector2(s * notch, s * 0.17), p + Vector2(0, s * 0.11)]), Color("#86afaf"))


func _draw_ice(square: Rect2, x: int, y: int) -> void:
	draw_rect(square, ICE if (x + y) % 2 == 0 else ICE_ALT)
	draw_rect(square.grow(-0.5), Color("#b7d9d7"), false, 1)
	if (x + y * 3) % 4 == 0:
		var p := square.position + square.size * Vector2(0.13, 0.75)
		draw_line(p, p + Vector2(10, -5), Color("#effaf0"), 1.3, true)
