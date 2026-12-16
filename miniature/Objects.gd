extends "res://miniature/Scenery.gd"


func vehicle(index):
	var paint = ["ff5241", "33bfc4", "f9bc35", "f47332"][index]
	var mower = index == 0
	var truck = index == 1
	var width = [21, 27, 22, 25][index]
	var length = [33, 49, 36, 39][index]
	var r = 5.5 if truck or index == 3 else 4.2
	for side in [-1, 1]:
		for end in [-1, 1]:
			var axle = Vector3(side * width * .43, r, length * .32 * end)
			var out = Vector3.RIGHT * side
			rod(axle - out * 3, axle + out * 3, r, "2b2640", r, 12)
			rod(axle + out * 3, axle + out * 3.6, r * .6, CREAM, -1, 10)
			rod(axle + out * 3.6, axle + out * 4, r * .29, DARK)
	block(0, r + 1, 0, width, 5, length, DARK, 2)
	block(0, r + 4, 0, width, 6, length, paint, 2)
	var front = length * .5
	block(0, r + 7, front - 6, width - 3, 6, 13, paint, 2)
	block(0, r + 5, front + .7, width * .47, 4.7, 1.5, DARK, .6)
	for i in [-1, 0, 1]:
		block(i * 3, r + 5, front + 1.6, 1, 3, .6, "a1b2bc")
	for side in [-1, 1]:
		block(side * width * .35, r + 6, front, 4.3, 4, 3, "ffef9a", 1.3)
		block(side * width * .35, r + 4, -front, 4, 3, 2, "e8344d", .7)
	block(0, r + 1, front + 1, width + 1, 3, 3.3, CREAM, 1)
	if mower:
		block(0, 3, 0, 29, 3, 12, "ffae23", 1.2)
		block(0, 12, -6, 13, 4, 12, DARK, 1.7)
		block(0, 16, -11, 13, 10, 4, DARK, 1.8)
		rod(Vector3(0, 10, 6), Vector3(0, 16, 3), 1, DARK)
		rod(Vector3(0, 16, 3), Vector3(0, 17, 2.7), 4.8, DARK)
		for j in 3:
			block(0, 14.33, 9 + j * 1.9, 10, .44, .93, DARK)
		return
	if truck:
		block(0, 17, 2, 24, 15, 21, GLASS, 3)
		block(0, 18, 12.5, 21, 3, .4, "67cad9")
		block(0, 12.6, -16, 22, 1.2, 13, DARK)
		for side in [-1, 1]:
			block(side * 12, 14, -16, 2.8, 6, 16, paint, 1.2)
		block(0, 14, -23, 25, 6, 3, paint, 1)
	else:
		block(0, 13, -7, 18, 12, 4, DARK, 1.8)
		block(0, 13, -2, 18, 3.5, 10, CREAM, 1.5)
	for side in [-1, 1]:
		for z in [-7, 10]:
			block(side * (width * .5 - 1.9), 18, z, 2, 14, 2, paint, .8)
		block(side * width * .5, 17, 9, 4, 2.5, 3, DARK, 1)
	block(0, 25, 1, width + 1, 4, 23, CREAM if index != 3 else DARK, 1.8)


func animal(kind):
	if kind == "Gator":
		oval(0, 5, 0, 15, 5, 8, "50af4c", 10)
		rod(Vector3(-10, 5, 0), Vector3(-26, 2, -5), 5, "62b03e", .5)
		block(14, 4, 0, 19, 5, 12, "ffdd70", 2)
		block(14, 7, 0, 20, 5, 13, "8cc83d", 2)
		for side in [-1, 1]:
			for x in [-9, 7]:
				oval(x, 2.3, side * 7, 4, 2.5, 3, "348847")
			oval(9, 10, side * 4, 3.4, 3.8, 3, CREAM)
			oval(11, 10.8, side * 4.8, 1.8, 2.1, 1.8, DARK)
			oval(20, 9.4, side * 3, 1.2, .75, 1.2, DARK)
			for x in [10, 15, 20]:
				rod(Vector3(x, 5.7, side * 6), Vector3(x, 3.6, side * 6), 1.2, CREAM, .1)
		for x in [-12, -7, -2, 3]:
			rod(Vector3(x, 8, 0), Vector3(x - 2, 13, 0), 3, "31854b", .2, 4)
		return
	var dog = kind == "K9"
	var coat = "cd783b" if dog else "9693a4"
	oval(0, 6, -1, 5, 5, 9, coat)
	oval(0, 11, 6, 6.5, 6.5, 6, coat)
	oval(0, 10, 10, 6, 3, 2, DARK)
	for side in [-1, 1]:
		rod(Vector3(side * 4, 14, 4), Vector3(side * 5, 20, 3), 3, DARK, .3, 5)
		oval(side * 3, 11, 11, 1.2, 1.6, 1, CREAM)
		for z in [-4, 4]:
			oval(side * 3, 3, z, 2, 3.3, 2, coat)
	oval(0, 8, 12, 3.5, 2.3, 3.5, CREAM)
	oval(0, 9, 15, 1.9, 1.4, 1.5, DARK)
	for j in 4:
		oval(0, 6 + j * 1.9, -9 - j * 2, 2.4, 2.8, 2.7, coat if j % 2 else DARK)


func prop(item):
	match item:
		"Chair", "Trolley":
			var cart = item == "Trolley"
			for side in [-1, 1]:
				for z in [-5, 5]:
					rod(Vector3(side * 6, 0, z), Vector3(side * 6, 9, z), 1, DARK)
					if cart:
						oval(side * 6, 1, z, 1.8, 1.8, 1.8, DARK)
				if cart:
					block(side * 6, 11, 1, 1, 7, 14, "93bbca")
			block(0, 8, 0, 14, 2, 14, "e45939", .8)
			block(0, 14, -6, 14, 11, 2, "91cbd5" if cart else "ff9947", .8)
		"Bin", "Cooler":
			block(0, 6, 0, 15, 12, 12, "197866" if item == "Bin" else "3b95de", 2)
			block(0, 12, 0, 16, 3, 13, CREAM, 1)
			block(0, 9, 6, 6, 2, 2, DARK)
		"Flamingo":
			flamingo(Vector3.ZERO)
		"Gnome":
			oval(0, 5, 0, 5, 5, 4, "3f75d6")
			oval(0, 9, 1, 5, 4, 4, CREAM)
			oval(0, 10, 5, 2, 1.7, 1.7, "ff9b77")
			rod(Vector3.UP * 12, Vector3(-2, 23, 0), 6, "ef4052", .3)
		"Traffic cone":
			block(0, 1, 0, 13, 2, 13, DARK, .8)
			rod(Vector3.UP, Vector3.UP * 16, 6, "ff6237", .6)
			rod(Vector3.UP * 7, Vector3.UP * 10, 4.35, CREAM, 3)
		"Coconut":
			oval(0, 5, 0, 5, 5, 5, "aa5b38")
		"Grass":
			for i in 7:
				rod(Vector3(i * 2 - 6, 0, 0), Vector3(i * 3 - 9, 9 + sin(i) * 3, 1), 1.7, "ffda32", .1, 4)
		"Flag":
			rod(Vector3.ZERO, Vector3.UP * 21, .86, CREAM)
			block(6, 18, 0, 12, 7, 1, "b773f6")
		"Barrier":
			for j in 6:
				block(0, 6, j * 4 - 10, 8, 12, 4, DARK if j % 2 else "ffb626", .7)
		_:
			var color = "ff6395" if item == "Noodle" else "de9648"
			rod(Vector3(-5, 0, 0), Vector3(5, 15, 0), 1.25, color, 2.2)
			match item:
				"Pan":
					oval(5, 15, 0, 6, 6, 1.6, DARK)
				"Blower", "Rubber mallet":
					block(5, 14, 0, 12, 7, 7, "785897" if item == "Rubber mallet" else "ffae12", 2)
				"Practice paddle":
					oval(5, 15, 0, 5, 6, 1, "3ac3ad")
