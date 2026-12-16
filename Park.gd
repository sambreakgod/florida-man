extends Node2D
const LOTS = [
	preload("res://art/lot0.png"),
	preload("res://art/lot1.png"),
	preload("res://art/lot2.png"),
	preload("res://art/lot3.png"),
	preload("res://art/lot4.png"),
	preload("res://art/lot5.png")
]
const PALM = preload("res://art/palm.png")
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


func box(x, y, a, b, c):
	draw_rect(Rect2(x, y, a, b), Color(c))


func _draw():
	var rng = RandomNumberGenerator.new()
	rng.seed = 51
	box(-300, -200, 1400, 1130, "237387")
	for j in 1700:
		var x = rng.randi_range(-240, 1020)
		var y = rng.randi_range(-140, 850)
		box(x, y, rng.randi_range(2, 14), 1, "409a9b")
	for i in 80:
		var depth = round(14 + 6 * sin(i * .54))
		box(-depth, i * 10, depth, 10, "eabc77")
		box(780, i * 10, depth, 10, "eabc77")
		box(i * 10, -depth, 10, depth, "eabc77")
		box(i * 10, 710, 10, depth, "eabc77")
	for x in range(0, 780, 10):
		for y in range(0, 710, 10):
			var road = y % 170 in [0, 10, 20, 30] or x in [350, 360, 370]
			if road:
				box(x, y, 10, 10, "575568")
				if x % 30 == 0 and y % 170 == 20:
					box(x, y, 9, 2, "ffdf8f")
			elif x % 180 in [100, 110] or y % 170 == 150:
				box(x, y, 10, 10, "e6b175")
				box(x + 2, y + 3, 3, 1, "cc9267")
			else:
				box(x, y, 10, 10, "8bbe59" if rng.randf() > .2 else "87ba56")
				var z = rng.randi_range(1, 7)
				box(x + z, y + 3, 2, 2, "509856")
				box(x + z - 1, y + 2, 1, 2, "ffec89" if z == 3 else "add456")
	for i in doors.size():
		var p = doors[i]
		box(p.x - 48, p.y - 9, 100, 11, "559354")
		draw_texture(LOTS[i % 6], p - Vector2(47, 60))
	for p in palms:
		draw_texture(PALM, p - Vector2(30, 65))
	for x in [50, 590]:
		box(x, 318, 90, 3, "884953")
		for j in range(0, 90, 8):
			box(x + j, 311, 5, 12, "ffdc9d")
	for x in [235, 310, 415]:
		for y in [499, 504, 514]:
			box(x, y, 39, 5, "773e45")
			box(x, y, 39, 3, "e68950")
	box(550, 542, 202, 125, "598746")
	box(556, 548, 190, 112, "277e81")
	for j in 70:
		var x = rng.randi_range(558, 730)
		var y = rng.randi_range(550, 653)
		box(x, y, 9, 2, "63c0a0")
		if j % 4 == 0:
			box(x, y, 6, 5, "9dbd40")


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
