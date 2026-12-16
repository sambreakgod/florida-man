extends Node2D
const TRUCK = preload("res://art/truck.png")
const MOWER = preload("res://art/mower.png")
const GATOR = preload("res://art/gator.png")
const HAIR = ["39253b", "ffbc55", "ad4836", "ece1bb", "4c3277"]
const SKIN = ["ffca8a", "ab6448", "f1a471", "754137"]
const SHIRT = ["f84d50", "3266ba", "ffb728", "52d6bd", "b256a4"]
const INK = "242039"
var g
var visible_park = Rect2()


func block(x, y, a, b, c):
	draw_rect(Rect2(x, y, a, b), Color(c))


func label(at, t, c = "fff6cd"):
	draw_set_transform(at.round(), 0, Vector2(.5, .5))
	var width = ThemeDB.fallback_font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
	block(-width / 2 - 4, -14, width + 8, 18, INK)
	draw_string(
		ThemeDB.fallback_font,
		Vector2(-width / 2, 0),
		t,
		HORIZONTAL_ALIGNMENT_LEFT,
		-1,
		13,
		Color(c)
	)
	draw_set_transform(Vector2.ZERO)


func person(at, look, direction, walking, action = false, zoom = 1, identity = -1):
	draw_set_transform(at.round(), 0, Vector2(zoom, zoom))
	var hair = HAIR[look[1]]
	var skin = SKIN[look[3]]
	var shirt = SHIRT[look[2]]
	var stride = roundi(sin(g.clock * (24 if g.sprint else 15) + identity) * 3) if walking else 0
	var lean = roundi(direction.x * (2 if walking else 1))
	var rear = direction.y < -.6
	var profile = absf(direction.x) > .7
	var eye_offset = roundi(direction.x * 3)
	var shade = Color(skin).darkened(.26)
	var fabric = Color(shirt).darkened(.3)
	block(-7, -2, 15, 3, "20233869")
	for side in [-1, 1]:
		var x = side * 3 - 2 + stride * side
		block(x, -6, 4, 6, "354165")
		block(x, -2, 5, 2, INK)
	block(-6, -13, 13, 9, INK)
	block(-5, -12, 11, 7, shirt)
	block(-2, -12, 4, 2, skin)
	block(-5, -6, 11, 2, fabric)
	block(-4, -11, 8, 1, Color(shirt).lightened(.22))
	if identity >= 0:
		block(-2, -10, 4, 3, ["fff2cb", "65ddd2", "f9ca5e"][identity % 3])
	else:
		block(-2, -8, 4, 2, "fff2cb")
	for side in [-1, 1]:
		block(side * 6 - 1, -11, 3, 5, shirt)
		block(side * 6 - 1, -8 - stride * side, 3, 3, skin)
	var a = -int(abs(stride) > 1 or (!walking and sin(g.clock * 3) > .65))
	block(-6, -22 + a, 13, 11, INK)
	block(-5 + lean, -21 + a, 10, 9, skin)
	block(-5 + lean, -15 + a, 10, 3, shade)
	block(-6 + lean, -18 + a, 2, 4, shade)
	block(4 + lean, -17 + a, 2, 3, skin)
	if rear:
		block(-5, -20 + a, 11, 8, hair)
	else:
		for x in [0] if profile else [-3, 2]:
			block(x + eye_offset, -17 + a, 2, 2, INK)
			block(x + eye_offset, -17 + a, 1, 1, "fff2cb")
		if identity in [4, 6]:
			block(-5, -18 + a, 11, 3, "285064")
		block(-1 + round(direction.x * 2), -13 + a, 3, 1, "883d45")
	block(-6, -23 + a, 13, 5, hair)
	block(-5, -22 + a, 7, 1, "fff1af80")
	match int(look[0]):
		0:
			block(-6, -19 + a, 3, 6, hair)
		1:
			block(-3, -27 + a, 6, 6, hair)
		2:
			block(-7, -21 + a, 3, 13, hair)
			block(5, -21 + a, 3, 13, hair)
	if identity < 0 and "Sun hat" in g.s.gear:
		block(-6, -25 + a, 12, 5, "f7b65d")
		block(-10, -21 + a, 20, 2, "d98d40")
	if identity in [0, 2, 6, 7, 20, 22]:
		block(-6, -23 + a, 12, 4, shirt)
		block(-7 + eye_offset, -20 + a, 15, 2, fabric)
	if action:
		var end = direction * 15 - Vector2(0, 9)
		var kick = identity < 0 and g.attack_kind == "Kick"
		var base = Vector2(0, -5 if kick else -9)
		draw_line(base, end, Color("354165") if kick else Color(shirt), 5)
		draw_line(base.lerp(end, .64), end, Color("f4ddac") if kick else Color(skin), 4)
		draw_arc(
			Vector2(0, -9), 18, direction.angle() - 1, direction.angle() + 1, 8, Color("fff7b8"), 2
		)
	draw_set_transform(Vector2.ZERO)


func prop(at, i):
	draw_set_transform(at.round())
	block(-7, -1, 15, 2, "23204575")
	match i:
		0, 6:
			for x in [-5, 4]:
				block(x, -9, 2, 10, INK)
			block(-6, -9, 13, 6, "ea5852" if i == 0 else "becad2")
			block(-7, -15, 3, 9, "fff1c0")
			block(-6, -14, 10, 3, "ed7451" if i == 0 else "8996a2")
		1:
			block(-5, -13, 11, 13, "235752")
			block(-6, -15, 13, 3, INK)
			block(-3, -11, 2, 9, "478870")
		7:
			block(-2, -11, 3, 11, "fd72ac")
			block(0, -17, 3, 9, "fd72ac")
			block(1, -17, 6, 3, "f9acd0")
			block(6, -16, 3, 2, INK)
		8:
			block(-8, -11, 16, 11, "4389bf")
			block(-8, -12, 16, 3, "fff2cb")
			block(-2, -6, 4, 2, "d5eeec")
		9:
			draw_colored_polygon(
				PackedVector2Array([Vector2(-7, 0), Vector2(0, -15), Vector2(7, 0)]),
				Color("ff914f")
			)
			block(-3, -7, 7, 3, "fff2cb")
		10:
			draw_circle(Vector2(0, -5), 5, Color("8b5048"))
			block(-2, -7, 3, 2, "f5d285")
		11, 12:
			draw_line(Vector2(-5, 1), Vector2(3, -13), Color("d6a064"), 3)
			if i == 11:
				block(-1, -18, 9, 9, "6aa8a0")
				block(0, -17, 7, 2, "b2dbc2")
			else:
				block(-4, -17, 15, 6, "705b91")
				block(-4, -17, 3, 6, "b697bf")
		_:
			draw_line(
				Vector2(-4, 0),
				Vector2(5, -14),
				Color(["ffbd68", "f44d92", "ef7743", "313654"][i - 2]),
				4
			)
			if i == 5:
				draw_circle(Vector2(5, -14), 6, Color(INK))
			if i == 4:
				block(-6, -10, 8, 8, "ffc646")
	draw_set_transform(Vector2.ZERO)


func _draw():
	if g.ui.page == "create":
		person(Vector2(115, 146), g.s.look, Vector2.DOWN, false, false, 4)
		return
	if g.s.room >= 0:
		label(Vector2(200, 61), g.park.SIGNS[g.s.room])
		if g.s.room == 12:
			for i in 6:
				prop(Vector2(130 + i * 28, 106), i)
		label(Vector2(200, 186), "RELEASE" if g.s.room == 13 else "EXIT")
	else:
		# Match the world camera and allow for tall sprites and overhead labels.
		visible_park = Rect2(g.camera - Vector2(200, 112.5), Vector2(400, 225)).grow(70)
		for i in 15:
			var pt = g.park.doors[i]
			if !visible_park.has_point(pt):
				continue
			if g.s.home and i == 0:
				block(pt.x - 25, pt.y - 31, 50, 6, "ffbf40")
			label(pt - Vector2(0, 36), g.park.SIGNS[i])
		for i in g.SPOTS.size():
			if !visible_park.has_point(g.SPOTS[i]):
				continue
			if i in g.s.broken_props:
				for chip in 4:
					var offset = Vector2(chip * 4 - 7, chip % 2 * 4)
					draw_rect(Rect2(g.SPOTS[i] + offset, Vector2(3, 2)), Color("db865c"))
			elif i not in g.s.removed:
				prop(g.SPOTS[i], i)
		if g.s.stars == 3 and g.roadblock.has_area():
			draw_rect(g.roadblock, Color("242039"))
			for stripe in range(0, 24, 6):
				draw_rect(
					Rect2(g.roadblock.position + Vector2(1, stripe), Vector2(6, 3)), Color("ffc54b")
				)
		for i in 4:
			if i + 5 in g.s.issues or (i == 3 and g.s.delivery):
				continue
			var at = g.side_pos(i)
			if i == 0:
				raccoon(at)
			elif i == 2:
				block(at.x - 4, at.y - 10, 9, 10, "fdf3ce")
				draw_colored_polygon(
					PackedVector2Array(
						[at + Vector2(-6, -9), at + Vector2(0, -20), at + Vector2(6, -9)]
					),
					Color.RED
				)
			label(at - Vector2(0, 21), ["Wallet", "START", "Gnome", "Peas"][i], "6af4ff")
		if 6 not in g.s.issues:
			label(Vector2(638, 360), "FINISH", "6af4ff")
		if g.s.step <= 5:
			draw_texture_rect(GATOR, Rect2(508, 587, 48, 18), false)
		if g.s.step == 3:
			for i in 3:
				if i not in g.s.grass:
					var pt = g.Chapter.GRASS[i]
					for j in range(-8, 10, 3):
						block(pt.x + j, pt.y - 8 + abs(j) / 2, 2, 10, "fff541")
		if g.event >= 0:
			var at = g.event_pos
			label(at - Vector2(0, 31), g.EVENTS[g.event][0])
			match g.event:
				0:
					draw_texture(GATOR, at - Vector2(32, 24))
				3:
					raccoon(at)
					prop(at + Vector2(-10, 1), 1)
				4:
					draw_texture(MOWER, at - Vector2(33, 36))
				5, 7, 10, 11, 13, 14:
					prop(at, [7, 8, 0, 5, 3, 9][[5, 7, 10, 11, 13, 14].find(g.event)])
				_:
					person(
						at,
						[0, 1, 0, 2],
						Vector2.LEFT if g.event == 1 else Vector2.RIGHT,
						true,
						g.event == 1 and sin(g.clock * 5) > 0
					)
					person(
						at - Vector2(24, 0),
						[1, 0, 1, 1],
						Vector2.RIGHT,
						true,
						g.event == 1 and sin(g.clock * 5) < 0
					)
		for npc in g.crowd:
			if !visible_park.has_point(npc.pos):
				continue
			if npc.mode == g.Resident.Mode.DOWN:
				label(npc.pos, "Z z z")
				continue
			var i = npc.id
			if i == 22:
				draw_set_transform(npc.pos.round(), 0, Vector2(-1 if npc.heading.x < 0 else 1, 1))
				block(-9, -8, 16, 7, "984d35")
				block(-3, -9, 7, 5, "354165")
				block(4, -13, 7, 9, "d38e4a")
				block(4, -16, 3, 6, INK)
				block(9, -9, 5, 4, INK)
				for leg in [-6, 4]:
					block(leg + roundi(sin(g.clock * 22 + leg) * 2), -3, 3, 4, INK)
				draw_set_transform(Vector2.ZERO)
			else:
				var look = (
					g.Resident.LOOKS[i]
					if i < 10
					else [i % 3, i % 5, 1 if i >= 20 else (i + 2) % 5, i % 4]
				)
				person(
					npc.pos,
					look,
					npc.heading,
					npc.walking,
					npc.mode == g.Resident.Mode.DEFEND and npc.cooldown > .8,
					1,
					i
				)
			if i < 10 or i >= 20:
				label(
					npc.pos - Vector2(0, 29),
					g.Resident.PEOPLE[i][0] if i < 10 else ("K9" if i == 22 else "LAW")
				)
		draw_legend()
		for i in g.Vehicle.TYPES.size():
			if i > 1 and g.Vehicle.TYPES[i][0] not in g.s.owned:
				continue
			var at = g.vehicle(i)
			if !visible_park.has_point(at):
				continue
			var width = 1 if i != g.car or g.engine.facing.x >= 0 else -1
			draw_set_transform(at.round(), 0, Vector2(width, 1))
			if i < 2:
				draw_texture(MOWER if !i else TRUCK, Vector2(-33, -32))
			else:
				draw_cart(i)
			draw_set_transform(Vector2.ZERO)
		if !g.shot.is_empty():
			prop(g.shot.point, g.ITEMS.keys().find(g.shot.item))
		if g.target() != Vector2.ZERO:
			label(g.target() - Vector2(0, 21 if g.s.step == 0 else 43), "▼", "ffdf43")
	if g.car < 0:
		var silhouette = g.p + (g.face * 3 if g.dodge > 0 else Vector2.ZERO)
		person(silhouette, g.s.look, g.face, g.moving or g.dodge > 0, g.attack > .12)
		if g.s.hand != "":
			prop(g.p + g.face * (18 if g.attack > .12 else 9), g.ITEMS.keys().find(g.s.hand))
		if g.dodge > 0:
			draw_circle(g.p, 13, Color.WHITE, false, 1)
	if g.freeze > 0:
		for ray in 7:
			var direction = Vector2.from_angle(ray * TAU / 7)
			draw_line(g.impact_at + direction * 5, g.impact_at + direction * 14, Color("ffdd7a"), 2)
		label(g.impact_at - Vector2(0, 23), "POW!", "ffbd46")


func raccoon(at):
	block(at.x - 9, at.y - 8, 18, 8, "655b68")
	block(at.x, at.y - 12, 11, 9, "ad9e8e")
	block(at.x, at.y - 10, 11, 4, INK)
	for x in [2, 7]:
		block(at.x + x, at.y - 9, 2, 2, "ffffff")


func draw_cart(index):
	var paint = "79d7a8" if index == 2 else "ec9b53"
	block(-21, -3, 43, 5, "20233869")
	for x in [-15, 12]:
		block(x, -8, 9, 10, INK)
		block(x + 2, -5, 5, 4, "636583")
	block(-20, -14, 42, 8, paint)
	block(-18, -9, 38, 4, Color(paint).darkened(.3))
	block(-14, -25, 2, 14, INK)
	block(9, -25, 2, 14, INK)
	block(-17, -27, 31, 4, paint)
	block(-12, -19, 10, 7, "644b61")
	block(18, -13, 4, 3, "fff2cb")


func draw_legend():
	if g.s.step < 4:
		return
	for hub in [g.Legend.BOARD, g.Legend.ARENA, g.Legend.POND, g.Legend.TRADE, g.Legend.MOTORS]:
		if !visible_park.has_point(hub):
			continue
		var title = {
			g.Legend.BOARD: "Job board", g.Legend.ARENA: "Rec court", g.Legend.POND: "Fishing dock",
			g.Legend.TRADE: "Second-hand", g.Legend.MOTORS: "Motors"
		}[hub]
		draw_circle(hub, 16, Color("ddb6ef90"), false, 1)
		label(hub - Vector2(0, 16), title, "e6a4ff")
	if g.legend.run.is_empty():
		return
	var run = g.legend.run
	var at = g.legend.point()
	if !visible_park.has_point(at) and run.title != "Alligator relocation":
		return
	var color = Color("e6a4ff")
	draw_arc(at, 18 + sin(g.clock * 6) * 2, 0, TAU, 20, color, 2)
	match run.title:
		"Lawn mowing":
			for x in range(-10, 11, 4):
				draw_line(at + Vector2(x, 3), at + Vector2(x + 2, -9), color, 2)
		"Rubbish collection", "Scrap metal collection", "Junk collecting":
			prop(at, 1 if run.title == "Rubbish collection" else 9)
		"Alligator relocation":
			draw_texture(GATOR, run.gator - Vector2(24, 18))
		"Handyman jobs":
			prop(at, 12)
		"Mower race":
			draw_line(at, at - Vector2(0, 20), Color.WHITE, 2)
			draw_rect(Rect2(at - Vector2(0, 20), Vector2(13, 8)), color)
		"Fishing":
			var float_at = at + Vector2(23, sin(g.clock * 5) * 2)
			draw_line(at - Vector2(0, 10), float_at, Color("f5eed4"), 1)
			draw_circle(float_at, 4 if g.legend.timing(g) else 2, color)
		"Arm wrestling", "Fighting tournament":
			person(at + Vector2(16, -8), [1, 1, 4, 2], Vector2.LEFT, false, g.legend.timing(g), 1, 5)
	label(at - Vector2(0, 32), run.title, "e6a4ff")
