extends RefCounted
# Bake a whole rigid part into a single vertex-coloured surface. Coordinates use
# park units, with +Y up and +Z towards the front of the miniature.
var small_scale = false
var vertices := PackedVector3Array()
var normals := PackedVector3Array()
var colors := PackedColorArray()
var indices := PackedInt32Array()


func mesh() -> ArrayMesh:
	var arrays = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var result = ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return result


func face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, paint: Color):
	var n = (d - a).cross(b - a).normalized()
	var start = vertices.size()
	for point in [a, b, c, d]:
		vertices.append(point)
		normals.append(n)
		colors.append(paint)
	for offset in [0, 1, 2, 0, 2, 3]:
		indices.append(start + offset)


func cap(ring: PackedVector3Array, paint: Color, normal: Vector3, top: bool):
	var start = vertices.size()
	vertices.append_array(ring)
	for i in ring.size():
		normals.append(normal)
		colors.append(paint)
		if i >= 2:
			indices.append(start)
			indices.append(start + (i - 1 if top else i))
			indices.append(start + (i if top else i - 1))


# Each horizontal profile specifies height, half width and half depth.
func loft(center: Vector3, profile: Array, color, sides = 10, basis = Basis.IDENTITY, squareness = 1.0):
	var previous := PackedVector3Array()
	var paint = Color(color)
	for j in profile.size():
		var row = profile[j]
		var ring := PackedVector3Array()
		for i in sides:
			var angle = TAU * (i + .5) / sides
			var x = cos(angle)
			var z = sin(angle)
			var offset = Vector3(
				signf(x) * pow(absf(x), squareness) * row[1], row[0],
				signf(z) * pow(absf(z), squareness) * row[2]
			)
			ring.append(center + basis * offset)
		if j == 0:
			cap(ring, paint, -basis.y, false)
		else:
			for i in sides:
				face(previous[i - 1], previous[i], ring[i], ring[i - 1], paint)
		previous = ring
	cap(previous, paint, basis.y, true)


func block(x, y, z, w, h, depth, color, bevel = 0.0, basis = Basis.IDENTITY):
	var half = Vector3(w, h, depth) * .5
	if small_scale and maxf(w, maxf(h, depth)) <= 10:
		bevel = 0.0
	var b = minf(bevel, minf(half.x, minf(half.y, half.z)) * .93)
	var paint = Color(color)
	var center = Vector3(x, y, z)
	var bottom := PackedVector3Array()
	for layer in (4 if b else 2):
		var inset = b if layer == 0 or layer == 3 else 0.0
		var extent = half - Vector3(inset, 0, inset)
		var height = [-half.y, b - half.y, half.y - b, half.y][layer] if b else half.y * (layer * 2 - 1)
		var ring := PackedVector3Array()
		for corner in [Vector2(1, 1), Vector2(-1, 1), Vector2(-1, -1), Vector2(1, -1)]:
			var point = Vector3(corner.x * extent.x, height, corner.y * extent.z)
			if b:
				var side = Vector3(corner.x, 0, 0) if corner.x != corner.y else Vector3(0, 0, corner.y)
				var other = Vector3(corner.x, 0, corner.y) - side
				ring.append(center + basis * (point - side * (b - inset * .8)))
				ring.append(center + basis * (point - other * (b - inset * .8)))
			else:
				ring.append(center + basis * point)
		if layer == 0:
			cap(ring, paint, -basis.y, false)
		else:
			for i in ring.size():
				face(bottom[i - 1], bottom[i], ring[i], ring[i - 1], paint)
		bottom = ring
	cap(bottom, paint, basis.y, true)


func oval(x, y, z, rx, ry, rz, color, sides = 8, basis = Basis.IDENTITY):
	if small_scale and sides <= 8:
		loft(Vector3(x, y, z), [
			[-ry * .88, rx * .5, rz * .5], [0, rx, rz], [ry * .88, rx * .5, rz * .5]
		], color, mini(sides, 6), basis)
		return
	loft(Vector3(x, y, z), [
		[-ry * .97, rx * .29, rz * .29], [-ry * .58, rx * .83, rz * .83],
		[0, rx, rz], [ry * .65, rx * .78, rz * .78], [ry * .97, rx * .3, rz * .3]
	], color, sides, basis)


func rod(a: Vector3, b: Vector3, r: float, color, tip = -1.0, sides = 7):
	var axis = b - a
	var end = r if tip < 0 else tip
	var rotation = Basis(Quaternion(Vector3.UP, axis.normalized()))
	loft(a, [[0, r, r], [axis.length(), end, end]], color, sides, rotation)
