extends Node2D

const PALETTES = [
	["bd7b5d", "edbc7e", "42918d"],
	["7a526a", "d28a54", "e9b74f"],
	["537d75", "9fc58a", "cd695f"],
	["6c7594", "c1a3cb", "eb9a75"],
	["806752", "d5a16f", "597f65"]
]
var layout = -1
var installed = []
var furniture: Array[Rect2] = []


func configure(index, furnishings = []):
	var current = furnishings if index == 0 else []
	if layout == index and installed == current:
		return
	layout = index
	installed = current.duplicate()
	furniture.clear()
	if layout < 0:
		return
	# Keep legacy spawn, release and exit positions clear in every room.
	var left = 101 + (layout % 3) * 14
	var right = 261 - (layout % 4) * 8
	furniture.append(Rect2(left, 80 + (layout % 4) * 15, 33 + (layout % 2) * 12, 18))
	furniture.append(Rect2(right, 83 + (layout % 3) * 21, 35, 20))
	if "Mini fridge" in installed:
		furniture.append(Rect2(286, 113, 16, 27))
	if "Lockbox" in installed:
		furniture.append(Rect2(102, 139, 25, 14))


func clear(point, radius):
	if !Rect2(86, 76, 228, 112).has_point(point):
		return false
	for object in furniture:
		if object.grow(radius).has_point(point):
			return false
	return true
