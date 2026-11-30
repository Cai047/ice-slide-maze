extends RefCounted

var rows: PackedStringArray
var start: Vector2i
var goal: Vector2i


func _init(layout: PackedStringArray) -> void:
	rows = layout
	for y in rows.size():
		for x in rows[y].length():
			match rows[y][x]:
				"S": start = Vector2i(x, y)
				"F": goal = Vector2i(x, y)


func is_wall(tile: Vector2i) -> bool:
	if tile.y < 0 or tile.y >= rows.size():
		return true
	if tile.x < 0 or tile.x >= rows[tile.y].length():
		return true
	return rows[tile.y][tile.x] == "#"


func slide(origin: Vector2i, direction: Vector2i) -> Vector2i:
	if absi(direction.x) + absi(direction.y) != 1:
		return origin
	var stop := origin
	while not is_wall(stop + direction):
		stop += direction
	return stop
