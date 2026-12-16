extends Node2D
const DISTRICTS = [
	"Palmetto Pines", "Downtown", "Swamp", "Sunburn Beach", "Billionaire Boulevard", "Theme Park"
]
const SIGNS = [
	"HOME",
	"BUCK",
	"LOT 3",
	"LOT 4",
	"LOT 5",
	"LOT 6",
	"LOT 7",
	"LOT 8",
	"LOT 9",
	"LOT 10",
	"LOT 11",
	"LOT 12",
	"MART",
	"POLICE",
	"HOSPITAL"
]
var doors = []
var walls = []
var palms = []


func _ready():
	for i in 15:
		var point = Vector2(110 + 180 * (i % 4), 120 + 170 * (i / 4))
		doors.append(point)
		walls.append(Rect2(point - Vector2(46, 50), Vector2(92, 46)))
	for x in [30, 205, 385, 565, 747]:
		for y in [100, 270, 440, 610]:
			palms.append(Vector2(x, y))
			walls.append(Rect2(x - 4, y - 6, 8, 8))
	walls.append(Rect2(556, 548, 190, 112))
	for x in [235, 310, 415]:
		walls.append(Rect2(x, 500, 39, 16))
	for x in [50, 590]:
		walls.append(Rect2(x, 318, 90, 4))
	build_navigation()


func clear(p, r):
	if !Rect2(10, 16, 760, 686).grow(-r).has_point(p):
		return false
	for wall in walls:
		if wall.grow(r).has_point(p):
			return false
	return true


# Four-way paths keep actors out of expanded collision footprints.
var navigation = AStarGrid2D.new()


func build_navigation():
	navigation.region = Rect2i(0, 0, 65, 59)
	navigation.cell_size = Vector2(12, 12)
	navigation.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_NEVER
	navigation.update()
	for x in 65:
		for y in 59:
			var cell = Vector2i(x, y)
			navigation.set_point_solid(cell, !clear(Vector2(cell) * 12, 6))


func closest_cell(point: Vector2) -> Vector2i:
	var center = Vector2i((point / 12).round())
	var best = Vector2i(-1, -1)
	var distance = INF
	for x in range(center.x - 3, center.x + 4):
		for y in range(center.y - 3, center.y + 4):
			var cell = Vector2i(x, y)
			if !navigation.region.has_point(cell) or navigation.is_point_solid(cell):
				continue
			var candidate = (Vector2(cell) * 12).distance_squared_to(point)
			if candidate < distance:
				distance = candidate
				best = cell
	return best


func route(from: Vector2, to: Vector2) -> PackedVector2Array:
	var first = closest_cell(from)
	var last = closest_cell(to)
	if first.x < 0 or last.x < 0:
		return PackedVector2Array()
	return navigation.get_point_path(first, last)
