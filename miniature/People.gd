extends Node3D
const Part = preload("res://miniature/Part.gd")
const Model = preload("res://miniature/Model.gd")
const HAIR = ["4c2730", "ffb434", "bf4b27", "efe2cb", "643772"]
const SKIN = ["ffbf84", "af643f", "ffac82", "804639"]
const SHIRT = ["ff4949", "248aca", "ffb91f", "30d4ac", "b663db"]
const INK = "302037"
const CREAM = "fff4cd"
var head: MeshInstance3D
var torso: MeshInstance3D
var legs = []
var arms = []
var identity: int


func part(model, paint):
	var node = Part.new()
	node.mesh = model.mesh()
	node.material_override = paint
	add_child(node)
	return node


func build(paint, look, index, gear = []):
	identity = index
	var skin = SKIN[look[3]]
	var hair = HAIR[look[1]]
	var shirt = SHIRT[look[2]]
	var police = index in [2, 20, 21]
	if police:
		shirt = "3760a6"
	var body = Model.new()
	body.small_scale = index >= 0
	body.loft(Vector3.ZERO, [[5, 4.5, 3.6], [7, 5.8, 4.4], [11, 5.6, 4.2],
		[14, 4.4, 3.2], [15, 2.7, 2.4]], shirt, 10)
	body.oval(0, 5.5, 0, 5.5, 2, 4, "354069")
	body.rod(Vector3(0, 6, 0), Vector3(0, 7, 0), 5.3, INK, 5.4, 10)
	body.block(0, 6.6, 5, 2.5, 1.5, .7, "ffca43")
	if police:
		body.oval(-2.4, 11, 3.7, 1.4, 1.5, .65, "ffca43", 5)
		body.block(0, 11, 4.25, 1.3, 6, .5, INK)
	elif "Work jacket" in gear:
		for x in [-2, 2]:
			body.block(x, 10, 3.9, 1.2, 6, .7, "ffb536")
	else:
		body.oval(0, 13, 2, 3.3, 1.3, 1.8, CREAM)
		for x in [-3, 0, 3]:
			body.oval(x, 10 if x else 8.8, 4 if !x else 3.4, .83, .85, .56, CREAM, 5)
	torso = part(body, paint)
	var arm = Model.new()
	arm.small_scale = index >= 0
	arm.oval(0, -.9, 0, 2.45, 2.85, 2.65, shirt)
	arm.rod(Vector3(0, -2, 0), Vector3(0, -5, .7), 1.7, skin)
	arm.oval(0, -5.6, 1, 2.25, 2.3, 2.45, skin)
	arm.oval(0, -5, 2.65, 1.35, 1.23, 1.1, skin)
	var leg = Model.new()
	leg.small_scale = index >= 0
	leg.rod(Vector3.ZERO, Vector3(0, -4, 0), 2.3, "34426b", 1.8)
	leg.block(0, -4.6, 1, 4.9, 3.3, 7.2, "954325" if "Boots" in gear else INK, 1.2)
	leg.block(0, -5.7, 1, 5, 1.2, 7.4, CREAM if "Boots" not in gear else "ea9f36", .5)
	if "Deck shoes" in gear:
		leg.block(0, -4.3, 2.4, 5, 2, 4, "26ced1", .8)
	for side in [-1, 1]:
		var sleeve = part(arm, paint) if side < 0 else arms[0].duplicate()
		var shoe = part(leg, paint) if side < 0 else legs[0].duplicate()
		if side > 0:
			add_child(sleeve)
			add_child(shoe)
		arms.append(sleeve)
		legs.append(shoe)
	head = part(make_head(look[0], skin, hair, shirt, police, "Sun hat" in gear), paint)


func make_head(style, skin, hair, shirt, police, sun_hat):
	var m = Model.new()
	m.small_scale = identity >= 0
	m.loft(Vector3.ZERO, [[-7, 4, 4], [-5.7, 7.9, 6.4], [-2, 9.3, 7.7],
		[3, 9.1, 7.6], [6.3, 7.4, 6.2], [8, 4, 3.6]], skin, 12, Basis.IDENTITY, .73)
	for side in [-1, 1]:
		m.oval(side * 9, -1, 0, 1.9, 2.5, 1.5, skin)
		m.oval(side * 9.6, -1, 1, 1, 1.4, .65, Color(skin).darkened(.22))
		m.oval(side * 5.7, -2.65, 6.7, 1.55, .87, .6, Color(skin).lerp(Color("f54855"), .44))
		if identity in [4, 6, 20, 21]:
			m.block(side * 3.6, .6, 7.35, 6.7, 4.3, 2.1, "20253d", 1)
			m.block(side * 3.6, 1.5, 8.5, 3.6, .68, .2, "87e7ff")
		else:
			var eye = side * 3.65
			m.oval(eye, .05, 7.2, 2.18, 2.57, 1.02, "fff9eb", 10)
			m.oval(eye - side * .26, 0, 8, 1.39, 1.94, .77, INK)
			m.oval(eye - .52, .86, 8.72, .5, .62, .24, "ffffff", 6)
			m.block(eye, 3.25, 7.65, 4.4, 1.25, 1.1, INK, .45, Basis(Vector3.BACK, side * .18))
	m.oval(0, -1.7, 8, 1.83, 1.42, 1.68, Color(skin).lerp(Color("ff7951"), .32))
	m.oval(.4, -4.15, 7.24, 3.1, 1.36, .65, "632338", 10)
	m.block(.45, -3.67, 7.95, 4.5, .95, .48, "fffbea", .2)
	if identity in [0, 2, 7, 8]:
		for side in [-1, 1]:
			m.oval(side * 2, -3, 8.15, 2.67, 1.27, .93, hair, 8, Basis(Vector3.BACK, -.24 * side))
	m.loft(Vector3.ZERO, [[3.9, 9.6, 7.9], [6.8, 9, 7.2], [8.7, 6.4, 5], [9.35, 3, 2]], hair, 12)
	m.oval(0, .7, -4, 9.55, 7.8, 5.12, hair, 10)
	for side in [-1, 1]:
		m.oval(side * 8.25, 2.9, 2, 1.95, 4.3, 3.65, hair)
	if sun_hat or police or identity in [0, 6, 7]:
		var hat = "ffcd5e" if sun_hat else ("27365c" if police else shirt)
		m.oval(0, 5.6, 0 if sun_hat else 3, 14 if sun_hat else 10.8, 1.1, 11, hat, 12)
		m.loft(Vector3.ZERO, [[5.8, 10, 8.8], [9.2, 9, 8], [11, 6, 5.4]], hat, 12)
		m.oval(0, 8, 8, 2.4, 2.1, .86, "ffbe34" if police else CREAM, 6)
	elif style == 0:
		for i in 4:
			m.oval(-6 + 4 * i, 6.7 + sin(i), 4.6, 3.7, 3.5, 4.6, hair, 8, Basis(Vector3.BACK, -.45))
		m.oval(0, -3.7, -6, 7, 6, 3.8, hair)
	elif style == 1:
		for i in 5:
			m.rod(Vector3(0, 6, i * 3 - 6), Vector3(0, 12 + sin(i), i * 3 - 7), 3.25, hair, .42)
	else:
		for side in [-1, 1]:
			m.oval(side * 8.5, -1, -1, 3, 9, 5, hair)
			m.oval(side * 5, 6, 5, 5.6, 2.8, 3.8, hair)
	return m


func pose(time, direction, walking, running, attack = 0.0, kind = "", dodge = 0.0, fall = -1.0, recoil = 0.0):
	var phase = time * (19 if running else 13) + identity
	var stride = sin(phase) if walking else 0.0
	var bounce = absf(stride) * (2.3 if running else 1.35)
	var swing = sin(PI * clampf(attack / .32, 0, 1))
	var roll = 1 - clampf(dodge / .18, 0, 1) if dodge > 0 else 0.0
	var flop = smoothstep(0.0, .34, fall)
	var yaw = atan2(direction.x, direction.y)
	# Somersault about the waist so the head clears the ground halfway through.
	var spin = roll * TAU
	var pitch = -flop * 1.53 + spin - recoil * .38
	rotation = Vector3(pitch, yaw, -.14 * stride + flop * .33)
	position += Vector3(direction.x, 0, direction.y) * (-14 * sin(spin) + swing * 2.3)
	position.y = bounce + flop * 7 + 14 * (1 - cos(spin)) + 6 * sin(roll * PI)
	if fall >= 0:
		position.y += 8 * absf(sin(fall * 10)) * maxf(0, 1 - fall * 1.7)
	torso.rotation = Vector3(.2 if running else 0.0, swing * .7, stride * .07)
	head.position = Vector3(0, 21 + sin(phase * .26) * .42, 0)
	head.rotation = Vector3(-.5 - .08 * stride + .18 * swing, sin(phase * .25) * .14, .12 * stride + .22 * recoil)
	head.scale = Vector3(1 + recoil * .23, 1 - recoil * .19, 1 + recoil * .13)
	if flop > .95:
		head.rotation.x = -.06
		head.rotation.z = sin(time * 6) * .1
	for i in 2:
		var side = i * 2 - 1
		var kick = swing if kind == "Kick" and i == 1 else 0.0
		var punch = swing if kind != "Kick" and i == 0 else 0.0
		legs[i].position = Vector3(side * 2.8, 6.2 + kick * 2, kick * 5)
		legs[i].rotation.x = -side * stride * .87 - kick * 1.63 + flop * .38
		arms[i].position = Vector3(side * 5, 12.5 + punch * 2.5, punch * 6)
		arms[i].rotation = Vector3(side * stride * .76 - punch * (2.65 if kind == "Throw" else 1.7),
			0, side * (.26 + flop * 1.4 + recoil * .85))
