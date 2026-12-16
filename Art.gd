extends Node2D
const TRUCK = preload("res://art/truck.png")
const MOWER = preload("res://art/mower.png")
const GATOR = preload("res://art/gator.png")
const HAIR = ["39253b", "ffbc55", "ad4836", "ece1bb", "4c3277"]
const SKIN = ["ffca8a", "ab6448", "f1a471", "754137"]
const SHIRT = ["f84d50", "3266ba", "ffb728", "52d6bd", "b256a4"]
const INK = "242039"
var g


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


func person(at, look, direction, walking, action = false, zoom = 1):
	draw_set_transform(at.round(), 0, Vector2(zoom, zoom))
	var hair = HAIR[look[1]]
	var skin = SKIN[look[3]]
	var shirt = SHIRT[look[2]]
	var stride = int(sin(g.clock * (21 if g.sprint else 13)) * 2) if walking else 0
	block(-7, -2, 15, 3, "20233869")
	for side in [-1, 1]:
		var x = side * 3 - 2 + stride * side
		block(x, -6, 4, 6, "354165")
		block(x, -2, 5, 2, INK)
	block(-6, -13, 13, 9, INK)
	block(-5, -12, 11, 7, shirt)
	block(-2, -12, 4, 2, skin)
	block(-5, -6, 11, 1, "a0474a")
	for side in [-1, 1]:
		block(side * 6 - 1, -11, 3, 5, shirt)
		block(side * 6 - 1, -8 - stride * side, 3, 3, skin)
	var a = -int(abs(stride) > 1 or (!walking and sin(g.clock * 3) > .65))
	block(-6, -22 + a, 13, 11, INK)
	block(-5, -21 + a, 11, 9, skin)
	if direction.y < -.6:
		block(-5, -20 + a, 11, 8, hair)
	else:
		for x in [-3, 2]:
			block(x + round(direction.x * 2), -17 + a, 2, 2, INK)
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
	if action:
		var end = direction * 15 - Vector2(0, 9)
		draw_line(Vector2(0, -9), end, Color(skin), 4)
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
		else:
			for x in [120, 280]:
				prop(Vector2(x, 112), 0)
		label(Vector2(200, 186), "RELEASE" if g.s.room == 13 else "EXIT")
	else:
		for i in 15:
			var pt = g.park.doors[i]
			if g.s.home and i == 0:
				block(pt.x - 25, pt.y - 31, 50, 6, "ffbf40")
			label(pt - Vector2(0, 36), g.park.SIGNS[i])
		for i in 7:
			if i not in g.s.removed:
				prop(g.SPOTS[i], i)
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
			label(at - Vector2(0, 31), g.EVENTS[g.event])
			match g.event:
				0:
					draw_texture(GATOR, at - Vector2(32, 24))
				3:
					raccoon(at)
					prop(at + Vector2(-10, 1), 1)
				4:
					draw_texture(MOWER, at - Vector2(33, 36))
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
			if npc.mode == g.Resident.Mode.DOWN:
				label(npc.pos, "Z z z")
				continue
			var i = npc.id
			person(
				npc.pos,
				[i % 3, i % 5, 1 if i == 2 or i >= 20 else (i + 2) % 5, i % 4],
				npc.heading,
				npc.walking
			)
			if i < 10 or i >= 20:
				label(npc.pos - Vector2(0, 29), g.Resident.PEOPLE[i][0] if i < 10 else "LAW")
		for i in 2:
			var at = g.vehicle(i)
			var width = 1 if i != g.car or g.engine.facing.x >= 0 else -1
			draw_set_transform(at.round(), 0, Vector2(width, 1))
			draw_texture(MOWER if !i else TRUCK, Vector2(-33, -32))
			draw_set_transform(Vector2.ZERO)
		if !g.shot.is_empty():
			prop(g.shot.point, g.ITEMS.keys().find(g.shot.item))
		if g.target() != Vector2.ZERO:
			label(g.target() - Vector2(0, 21 if g.s.step == 0 else 43), "▼", "ffdf43")
	if g.car < 0:
		person(g.p, g.s.look, g.face, g.moving, g.attack > .12)
		if g.s.hand != "":
			prop(g.p + g.face * (18 if g.attack > .12 else 9), g.ITEMS.keys().find(g.s.hand))
		if g.dodge > 0:
			draw_circle(g.p, 13, Color.WHITE, false, 1)
	if g.freeze > 0:
		label(g.p - Vector2(0, 35), "POW!", "ffbd46")


func raccoon(at):
	block(at.x - 9, at.y - 8, 18, 8, "655b68")
	block(at.x, at.y - 12, 11, 9, "ad9e8e")
	block(at.x, at.y - 10, 11, 4, INK)
	for x in [2, 7]:
		block(at.x + x, at.y - 9, 2, 2, "ffffff")
