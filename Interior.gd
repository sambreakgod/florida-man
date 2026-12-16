extends Node2D

const PALETTES = [
	["bd7b5d", "edbc7e", "42918d"],
	["7a526a", "d28a54", "e9b74f"],
	["537d75", "9fc58a", "cd695f"],
	["6c7594", "c1a3cb", "eb9a75"],
	["806752", "d5a16f", "597f65"]
]
var layout = -1
var furniture: Array[Rect2] = []


func configure(index):
	if layout == index:
		return
	layout = index
	furniture.clear()
	if layout < 0:
		return
	# Keep legacy spawn, release and exit positions clear in every room.
	var left = 101 + (layout % 3) * 14
	var right = 261 - (layout % 4) * 8
	furniture.append(Rect2(left, 80 + (layout % 4) * 15, 33 + (layout % 2) * 12, 18))
	furniture.append(Rect2(right, 83 + (layout % 3) * 21, 35, 20))
	queue_redraw()


func clear(point, radius):
	if !Rect2(86, 76, 228, 112).has_point(point):
		return false
	for object in furniture:
		if object.grow(radius).has_point(point):
			return false
	return true


func paint(rect, color):
	draw_rect(rect, Color(color))


func _draw():
	if layout < 0:
		return
	var palette = PALETTES[layout % PALETTES.size()]
	for x in range(80, 320, 16):
		for y in range(48, 192, 16):
			paint(Rect2(x, y, 16, 16), palette[int((x + y) % 32 == 0)])
	paint(Rect2(80, 34, 240, 40), palette[2])
	for x in [100, 250]:
		paint(Rect2(x, 42, 42, 22), "242039")
		paint(Rect2(x + 2, 44, 38, 18), "91d8ce")
		paint(Rect2(x + 20, 44, 2, 18), "fff2cb")
	for i in 3 + layout % 4:
		var x = 159 + i * 12
		paint(Rect2(x, 44 + i % 2 * 4, 9, 13), "342945")
		paint(Rect2(x + 2, 46 + i % 2 * 4, 5, 7), palette[i % 3])
	paint(Rect2(158, 119, 80, 47), "51394f")
	paint(Rect2(161, 122, 74, 41), palette[2])
	for y in range(126, 160, 7):
		paint(Rect2(166, y, 64, 2), palette[1])
	for i in furniture.size():
		var object = furniture[i]
		paint(object.grow(2), "342945")
		paint(object, palette[(i + 1) % 3])
		paint(Rect2(object.position + Vector2(2, 2), Vector2(object.size.x - 4, 4)), "fff2cb")
		if (layout + i) % 2:
			for offset in range(4, int(object.size.x) - 5, 8):
				paint(
					Rect2(object.position + Vector2(offset, 8), Vector2(5, 7)), palette[offset % 3]
				)
		else:
			paint(Rect2(object.position + Vector2(6, 8), Vector2(12, 8)), "293f59")
	paint(Rect2(170, 170, 60, 22), "ed5850")
	paint(Rect2(174, 174, 52, 14), "a94353")
