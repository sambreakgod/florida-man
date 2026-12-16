extends "res://miniature/Model.gd"
const CREAM = "fff1c9"
const DARK = "32405a"
const GLASS = "367e9f"
const WALLS = ["27c6b5", "ff8062", "8495ef", "ffc14a", "ff879e", "55bce2"]
const TRIM = ["ff6747", "239797", "efa535", "ec5455", "584287", "ff8854"]


# Flat markings have no underside or side walls. The camera always looks down.
func patch(x, y, z, width, depth, color):
	var dx = width * .5
	var dz = depth * .5
	face(Vector3(x + dx, y, z + dz), Vector3(x - dx, y, z + dz),
		Vector3(x - dx, y, z - dz), Vector3(x + dx, y, z - dz), Color(color))


func terrain(park):
	small_scale = true
	var rng = RandomNumberGenerator.new()
	rng.seed = 76
	block(390, -6, 355, 1600, 2, 1500, "26bed0")
	block(390, -4, 355, 812, 4, 738, "ffe298", 1.8)
	block(390, -1.65, 355, 780, 2.9, 710, "9bdd65", 1)
	for i in 2:
		var edge = -3 if !i else 783
		for j in range(28, 700, 40):
			oval(edge, -1.45, j, 6 + sin(j) * 3, 1.1, 21, "85c558", 7)
	for i in 240:
		var x = rng.randf_range(-210, 990)
		var z = rng.randf_range(-200, 920)
		if !Rect2(-16, -14, 812, 738).has_point(Vector2(x, z)):
			patch(x, -4.8, z, rng.randf_range(4, 22), 1.5, "80efe2")
	for i in 600:
		var x = rng.randf_range(5, 775)
		var z = rng.randf_range(5, 705)
		if int(z) % 170 < 45 or absf(x - 365) < 22:
			continue
		var tint = "80c956" if i % 2 else "ade46b"
		patch(x, -.12, z, rng.randf_range(2, 7), 1.5, tint)
		if i % 6 == 0 and park.clear(Vector2(x, z), 3):
			rod(Vector3(x, 0, z), Vector3(x + 1.5, 2.7, z), 1, "50a54f", .2, 4)
			rod(Vector3(x, 0, z), Vector3(x - 1, 2, z), .8, "ffeb7e", .4, 4)
	for p in park.doors:
		block(p.x, -.04, p.y - 27, 92, .18, 46, "d4b089")
		for side in [-1, 1]:
			for k in 3:
				var px = p.x + side * (25 + 4 * k)
				var pz = p.y + 3 + sin(k * 4) * 2.3
				rod(Vector3(px, 0, pz), Vector3(px, 3.1, pz), .53, "389e54")
				oval(px, 3.6, pz, 1.76, 1.26, 1.76, CREAM if k == 1 else "ffb931", 5)
		block(p.x, -.05, p.y + 24, 14, .14, 53, "eed295")
		for j in 4:
			block(p.x, .05, p.y + 6 + j * 11, 12, .17, 9.8, "fff0c0")
	for y in [20, 190, 360, 530, 700]:
		block(390, .05, y, 780, .26, 42, "f4d999")
		block(390, .2, y, 780, .2, 36, "75758b")
		for side in [-1, 1]:
			block(390, .29, y + side * 16.5, 780, .15, 1, "b6aec0")
			for j in range(10, 780, 18):
				patch(j, .34, y + side * 19.5, .76, 3, "d8b27e")
		for x in range(15, 780, 28):
			if abs(x - 365) > 18:
				patch(x, .38, y, 12, 1.7, "ffe996")
	block(365, .34, 355, 33, .1, 710, "797891")
	for y in range(55, 690, 28):
		if abs(y % 170 - 20) > 25:
			patch(365, .48, y, 1.5, 11, CREAM)


func fence():
	for y in [4, 10]:
		block(45, y, 0, 90, 2.3, 2.5, "b76443")
	for j in range(3, 90, 8):
		block(j, 7, 1, 6, 15, 2.8, CREAM, 1)


func poolside():
	small_scale = true
	var rng = RandomNumberGenerator.new()
	rng.seed = 52
	for x in [235, 310, 415]:
		for j in [6, 32]:
			block(x + j, 4, 508, 3, 8, 15, "7c4540")
		for z in [500, 505, 510, 515]:
			block(x + 19, 8 if z in [505, 510] else 5, z, 39, 2.2, 4.7, "eb7943", .76)
	block(651, .26, 604, 197, .6, 120, "70a74b")
	block(651, .63, 604, 190, .3, 112, "258e9e")
	for i in 48:
		var x = rng.randf_range(564, 738)
		var z = rng.randf_range(556, 652)
		patch(x, .92, z, 9, 1.1, "61dccc")
		if i % 4 == 0:
			oval(x, 1, z, 5, .4, 4, "6acf6f")
			oval(x, 2.2, z, 1.8, 1.6, 1.8, "ffaac2")
	for i in 7:
		block(540 + i * 6, 2, 629, 5.75, 2.8, 16, "df995e", .6)
	for z in [621, 637]:
		rod(Vector3(574, 0, z), Vector3(574, 7, z), 2, "ae6044")


func window(x, y, z, width):
	block(x, y, z, width + 3, 15, 2.6, CREAM, 1)
	block(x, y, z + 1.5, width, 12, 1.6, DARK, .6)
	for side in [-1, 1]:
		var pane = x + side * width * .244
		block(pane, y, z + 2.4, width * .42, 10.2, .6, GLASS)
		block(pane, y + 2, z + 2.8, width * .42, 3.7, .25, "6fcee2")
	block(x, y - 7, z + 2.5, width + 4, 2, 4, CREAM, .8)


func trailer(index):
	small_scale = true
	# Origin is the door trigger. Keep the front stoop at ground level.
	var paint = WALLS[index % 6]
	var accent = TRIM[index % 6]
	var service = index >= 12
	if service:
		paint = ["ff9650", "3976bf", "ff7770"][index - 12]
		accent = ["ee4d3f", "263b68", "dc3c52"][index - 12]
	for x in [-33, 33]:
		rod(Vector3(x, 4, -12), Vector3(x, 4, -3), 5, DARK, 5, 10)
		rod(Vector3(x, 4, -3), Vector3(x, 4, -2), 2.7, CREAM)
	block(0, 3, -27, 87, 5, 42, "495670", 1.6)
	block(0, 17, -27, 92, 28, 46, paint, 3)
	block(0, 22, -27, 92.6, 17, 46.5, CREAM, 2.6)
	for y in [6, 9, 12]:
		block(0, y, -3.85, 86, .7, .55, Color(paint).darkened(.13))
	block(0, 30, -27, 96, 5, 49, accent, 2.3)
	block(0, 33, -27, 94, 4.6, 47, "fff0cf", 2.2)
	for x in range(-40, 43, 8):
		block(x, 35.33, -27, 1.2, .65, 41, "edd7b8")
	block(26, 37, -34, 19, 5.1, 14, "cfbdae", 2)
	for x in range(20, 34, 3):
		block(x, 39.6, -34, 1.6, .4, 9, "857c87")
	if !service:
		rod(Vector3(-29, 35, -34), Vector3(-29, 44, -34), .8, DARK)
		oval(-29, 45, -34, 6.5, 2, 6.5, CREAM, 10, Basis(Vector3.BACK, .55))
		rod(Vector3(-29, 45, -34), Vector3(-32, 49, -34), .63, DARK)
	else:
		block(-20, 38, -29, 31, 6, 14, paint, 2)
		if index == 14:
			block(-20, 41.5, -29, 6, 1, 13, CREAM)
			block(-20, 41.7, -29, 16, 1, 5, CREAM)
		if index == 13:
			for side in [-1, 1]:
				block(-20 + side * 8, 43, -29, 11, 5, 9, "ff4949" if side < 0 else "37caff", 2)
	for side in [-1, 1]:
		window(side * 27, 20, -4, 18 if !service else 23)
		if !service:
			for dx in [-12, 12]:
				block(side * 27 + dx, 20, -2, 3.4, 14, 2, accent, .65)
	block(0, 14, -3, 17, 25, 2.4, DARK, 1)
	block(0, 14, -1.7, 14, 23, 1.4, accent, .5)
	block(0, 19, -.8, 10, 9, 1.1, CREAM)
	block(0, 19, -.15, 8, 7, .5, GLASS)
	oval(4.4, 11, 0, 1.4, 1.4, 1.35, "ffcf42")
	for j in 2:
		block(0, 1.7 - j * .7, 1 + j * 4, 22 + j * 4, 2, 5, CREAM, .76)
	var strips = 15 if service else 5
	for i in strips:
		var x = (i - (strips - 1) * .5) * 5.6
		block(x, 28.5, 1, 5.66, 2, 10, CREAM if i % 2 else accent, .6, Basis(Vector3.RIGHT, .26))
		oval(x, 26.6, 5.6, 2.94, 1.85, 1, CREAM if i % 2 else accent)
	for side in [-1, 1]:
		for j in 3:
			var x = side * (37 + j * 5)
			oval(x, 3.5, -1 - j, 5.5, 5 + j, 5.4, ["25966a", "41b55c", "78cb44"][j])
			oval(x, 7 + j, 2 - j, 1.6, 1.75, 1.65, "ff7191" if j % 2 else "ffcd35")


func palm():
	var base = Vector3.ZERO
	for j in 7:
		var end = Vector3(sin(j * .5) * 4, 6 + j * 6, 0)
		rod(base, end, 4.4 - j * .3, "bb7141" if j % 2 else "dd9757", 3.7 - j * .3)
		base = end
	for i in 11:
		var angle = i * 2.4
		var outward = Vector3(cos(angle), 0, sin(angle))
		var side = outward.cross(Vector3.UP)
		var last = base
		var width = .4
		var green = Color(["25ad65", "67cf45", "149966", "9edd3d"][i % 4])
		for j in 5:
			var t = (j + 1) * .2
			var point = base + outward * (29 - i * .65) * t
			point.y += sin(t * PI) * 10 + (i * 1.8 - 9) * t
			var next = sin(t * PI) * 7.3 + .1
			for sign_side in [-1, 1]:
				var edge = side * sign_side - Vector3.UP * .5
				var tint = green if sign_side > 0 else green.darkened(.16)
				if sign_side > 0:
					face(last, point, point + edge * next, last + edge * width, tint)
				else:
					face(last + edge * width, point + edge * next, point, last, tint)
			last = point
			width = next
	for x in [-3, 2]:
		oval(x, 39, 3, 3.3, 4, 3.2, "995238")


func interior(room):
	var palette = room.PALETTES[room.layout % room.PALETTES.size()]
	block(200, -4, 131, 244, 8, 128, DARK, 3)
	for i in 12:
		block(200, 0, 76 + i * 10, 240, .84, 9.84, "f5c389" if i % 2 else "eab37e", .32)
	block(200, 22, 69, 244, 46, 6, palette[2], 2)
	block(200, 45, 69, 246, 4, 7, CREAM, 1)
	block(200, 2.5, 73, 234, 4, 3, CREAM, .8)
	for j in range(7):
		var z = 81 + j * 15
		for side in [-1, 1]:
			block(200 + 115 * side, 1, z, 3, 1, 14.4, palette[0])
	for side in [-1, 1]:
		var x = 200 + side * 98
		rod(Vector3(x, 0, 81), Vector3(x, 8, 81), 4.2, "d56849", 6.0)
		for leaf in [-1, 0, 1]:
			var end = Vector3(x + leaf * 7, 20 - abs(leaf) * 3, 81 + leaf * 3)
			rod(Vector3(x, 7, 81), end, 3.4, "62be61" if leaf else "27895f", .3)
	for side in [-1, 1]:
		block(200 + side * 120, 8, 131, 6, 17, 124, palette[2], 2)
		window(200 + side * 69, 26, 72, 36)
	block(200, .64, 142, 79, .35, 46, "cf4774" if "Floor rug" in room.installed else palette[2])
	for y in [123, 161]:
		block(200, .91, y, 76, .22, 1.8, CREAM)
	for side in [-1, 1]:
		for i in 10:
			block(200 + side * 40, .76, 124 + i * 4, 5, .4, 1.6, CREAM)
		for i in 3:
			block(200 + side * (18 + i * 5), .93, 142, 4, .3, 4,
				CREAM, 0, Basis(Vector3.UP, PI / 4))
	block(200, .6, 181, 60, .5, 21, "ff524c")
	for i in room.furniture.size():
		var rect = room.furniture[i]
		var x = rect.get_center().x
		var z = rect.get_center().y
		var w = rect.size.x
		if i == 0 and "Couch" in room.installed:
			block(x, 6, z, w, 12, 18, "20748b", 3)
			block(x, 13, z - 7, w, 16, 6, "3198ae", 2.8)
			for side in [-1, 1]:
				block(x + side * 7, 12, z + 1, 13.5, 4, 13, "7ee5cd", 1.9)
				block(x + side * 15, 11, z, 5, 9, 18, "3198ae", 2)
		elif i >= 2:
			var h = 28 if w == 16 else 12
			block(x, h / 2, z, w, h, rect.size.y, CREAM if h == 28 else DARK, 2)
			block(x, h * .65, rect.end.y, w - 5, 2.5, 2, "f29d44")
		else:
			block(x, 6, z, w - 3, 12, rect.size.y - 2, "a15740", 2)
			block(x, 12, z, w, 3, rect.size.y, CREAM, 1)
			for j in [-1, 1]:
				block(x + j * 6, 15, z, 10, 3, 8, palette[j + 1], 1)
	if "Neon flamingo" in room.installed:
		flamingo(Vector3(200, 16, 74))


func flamingo(at):
	rod(at, at + Vector3(0, 10, 0), .62, "ff8c54")
	oval(at.x, at.y + 10, at.z, 6, 4, 3.6, "fc4b86")
	rod(at + Vector3(4, 10, 0), at + Vector3(4, 18, 0), 1.45, "ff70a0")
	oval(at.x + 5, at.y + 18, at.z, 3, 2.8, 2.4, "ff70a0")
	rod(at + Vector3(7, 18, 0), at + Vector3(11, 16, 0), 1.8, DARK, .25)
	oval(at.x + 5, at.y + 19, at.z + 2, .65, .65, .6, DARK)
