extends Node2D
const SUN = preload("res://art/sunset.png")
const INK = "242039"
const GOLD = "ffcd51"
const PAPER = "fff2cb"
const BUTTONS = {
	"Hit": Vector2(739, 365),
	"Kick": Vector2(659, 390),
	"Dodge": Vector2(585, 353),
	"Run": Vector2(731, 280),
	"Throw": Vector2(574, 270),
	"Use": Vector2(651, 300),
	"Bag": Vector2(606, 39),
	"Pause": Vector2(523, 39)
}
var page = ""
var g
var touches = {}
var stick = Vector2.ZERO
var previous = "title"
var field
var preview
var sheet = 0


func box(x, y, w, h, c):
	draw_rect(Rect2(x, y, w, h), Color(c))


func txt(x, y, t, size = 16, c = PAPER):
	draw_string(
		ThemeDB.fallback_font, Vector2(x, y), str(t), HORIZONTAL_ALIGNMENT_LEFT, -1, size, Color(c)
	)


func button(t, x, y, cb, w = 245, h = 46):
	var b = Button.new()
	add_child(b)
	b.text = t
	b.position = Vector2(x, y)
	b.size = Vector2(w, h)
	b.add_theme_font_size_override("font_size", 18)
	for state in ["normal", "hover", "pressed", "focus"]:
		var style = StyleBoxFlat.new()
		style.bg_color = Color("205562" if state == "normal" else "bb4948")
		style.border_color = Color(GOLD if state != "normal" else "62c8ac")
		style.set_border_width_all(2)
		style.border_width_bottom = 5
		if state == "focus":
			style.draw_center = false
		b.add_theme_stylebox_override(state, style)
	b.pressed.connect(cb)
	return b


func open(next):
	touches.clear()
	stick = Vector2.ZERO
	for child in get_children():
		remove_child(child)
		child.queue_free()
	page = next
	g.update_view()
	match page:
		"title":
			button(
				"NEW GAME",
				495,
				181,
				func():
					g.s = g.Chapter.fresh()
					open("create")
			)
			button("CONTINUE", 495, 241, func(): g.start(g.Chapter.read_game(g.save_path))).disabled = !(
				FileAccess.file_exists(g.save_path)
			)
			button("SETTINGS", 495, 301, settings)
		"create":
			field = LineEdit.new()
			add_child(field)
			field.position = Vector2(395, 70)
			field.size = Vector2(270, 43)
			field.max_length = 14
			field.text = g.s.name
			field.text_changed.connect(func(t): g.s.name = t)
			preview = g.Art.new()
			preview.g = g
			add_child(preview)
			preview.scale = Vector2(2, 2)
			var options = [
				["Mullet", "Hawk", "Long"],
				["Coffee", "Gold", "Rust", "Silver", "Plum"],
				["Cherry", "Sea", "Sun", "Mint", "Lilac"],
				["Sand", "Bronze", "Peach", "Umber"]
			]
			for i in 4:
				var values = options[i]
				button(
					["Style", "Hair", "Shirt", "Skin"][i] + "   ›   " + values[g.s.look[i]],
					395,
					125 + 52 * i,
					func(): cycle(i, values.size()),
					270
				)
			button("Back", 120, 360, func(): open("title"), 185)
			button("Move in!", 395, 360, func(): g.start(g.s), 270)
		"Pause":
			var titles = [
				"Resume",
				"Inventory",
				"Statistics",
				"The Florida Times",
				"Save game",
				"Settings",
				"Main menu"
			]
			for i in titles.size():
				button(titles[i], 275, 65 + i * 52, func(): pause_choice(i))
		"Settings":
			button(
				"Sound   " + ("ON" if g.sound else "OFF"),
				275,
				140,
				func():
					g.sound = !g.sound
					open(page)
			)
			button("Back", 275, 325, func(): open(previous))
		"Bag", "Shop":
			var items = g.GOODS.keys() if page == "Shop" else g.s.bag.keys()
			for i in items.size():
				var item = items[i]
				var title = (
					item + "   $" + str(g.price(item))
					if page == "Shop"
					else item + "   ×" + str(g.s.bag[item])
				)
				button(title, 96 + (i % 2) * 310, 93 + (i / 2) * 62, func(): select_item(item), 205)
				if page == "Bag":
					button(
						"Sell",
						306 + (i % 2) * 310,
						93 + (i / 2) * 62,
						func():
							g.use(item, true)
							open(page),
						85
					)
			button("Close", 275, 377, func(): open("play"))
		"Statistics", "Times":
			button("Back", 275, 375, func(): open("Pause"))
			if page == "Times":
				button(
					"Next issue",
					550,
					375,
					func():
						sheet = 1 - sheet
						open(page),
					175
				)


func cycle(i, count):
	g.s.look[i] = (g.s.look[i] + 1) % count
	open(page)


func select_item(item):
	if page == "Shop":
		g.buy(item)
	else:
		g.use(item)
	open(page)


func settings():
	previous = page
	open("Settings")


func pause_choice(i):
	match i:
		4:
			g.note("Saved!" if g.save_game() else "Save failed")
			open("play")
		5:
			settings()
		_:
			open(["play", "Bag", "Statistics", "Times", "", "", "title"][i])


func axis():
	var v = Vector2(
		int(Input.is_key_pressed(KEY_D)) - int(Input.is_key_pressed(KEY_A)),
		int(Input.is_key_pressed(KEY_S)) - int(Input.is_key_pressed(KEY_W))
	)
	return (v + stick).limit_length()


func held(action):
	return action in touches.values() or (action == "Run" and Input.is_key_pressed(KEY_SHIFT))


func trigger(action):
	match action:
		"Use":
			g.interact()
		"Hit", "Kick", "Throw":
			g.strike(action)
		"Dodge":
			if g.car < 0 and g.dodge <= 0 and g.s.energy >= 18:
				g.dodge = .18
				g.s.energy -= 18
		"Bag", "Pause":
			open(action)


func _input(e):
	if e is InputEventKey and e.pressed and !e.echo:
		if e.keycode == KEY_ESCAPE and page in ["Bag", "Shop", "Pause", "Statistics", "Times"]:
			open("play")
		elif page == "play":
			trigger(
				(
					{
						KEY_ESCAPE: "Pause",
						KEY_I: "Bag",
						KEY_E: "Use",
						KEY_SPACE: "Dodge",
						KEY_J: "Hit",
						KEY_K: "Kick",
						KEY_Q: "Throw"
					}
					. get(e.keycode, "")
				)
			)
	if page != "play":
		return
	if e is InputEventScreenTouch or (e is InputEventMouseButton and e.device != -1):
		var id = e.index if e is InputEventScreenTouch else -1
		if !e.pressed:
			if touches.get(id) == "stick":
				stick = Vector2.ZERO
			touches.erase(id)
			return
		for key in BUTTONS:
			if BUTTONS[key].distance_to(e.position) < 36:
				touches[id] = key
				trigger(key)
				return
		if e.position.distance_to(Vector2(108, 339)) < 99:
			touches[id] = "stick"
			stick = ((e.position - Vector2(108, 339)) / 55).limit_length()
		elif id == -1:
			g.face = (e.position - Vector2(400, 225)).normalized()
			trigger("Hit")
	if (
		(e is InputEventScreenDrag and touches.get(e.index) == "stick")
		or (e is InputEventMouseMotion and touches.get(-1) == "stick")
	):
		stick = ((e.position - Vector2(108, 339)) / 55).limit_length()


func _draw():
	if page == "play":
		hud()
		return
	if page == "title":
		draw_texture_rect(SUN, Rect2(0, 0, 800, 450), false)
		box(462, 23, 312, 363, "241d39ed")
		box(462, 23, 312, 5, GOLD)
		for i in 2:
			var t = ["FLORIDA", "MAN"][i]
			var x = [483, 521][i]
			txt(x + 4, 96 + i * 64, t, 58, "b64046")
			txt(x, 90 + i * 64, t, 58, PAPER if !i else GOLD)
		box(17, 397, 250, 33, INK)
		txt(31, 420, "BREAKGOD  /  STUDIOS", 18, GOLD)
		return
	box(0, 0, 800, 450, "211f38")
	box(50, 54, 700, 3, "4caa99")
	txt(
		70,
		40,
		{"create": "NEW RESIDENT", "Times": "THE FLORIDA TIMES"}.get(page, page.to_upper()),
		26,
		GOLD
	)
	match page:
		"create":
			txt(320, 98, "Name")
		"Settings":
			txt(110, 240, "WASD move / steer    Shift sprint    Space dodge    E use")
			txt(110, 272, "J hit    K kick    Q throw    I inventory    Esc pause")
		"Shop", "Bag":
			txt(
				95,
				80,
				(
					"$%d    %s    %s"
					% [
						g.s.cash,
						g.s.hand,
						"Buy supplies" if page == "Shop" else "Tap to use or equip • Sell for $2"
					]
				)
			)
			txt(95, 348, "Equipped   " + str(g.s.gear) + "   |   " + str(g.s.owned))
		"Statistics":
			txt(
				90,
				94,
				"%s   Lv %d    XP %d    $%d" % [g.s.name, 1 + g.s.xp / 100, g.s.xp, g.s.cash],
				21
			)
			txt(
				90,
				129,
				"Infamy %d     Respect %d     Arrests %d" % [g.s.infamy, g.s.respect, g.s.record]
			)
			for i in 6:
				txt(
					90,
					172 + i * 31,
					(
						["Strength", "Agility", "Intelligence", "Charisma", "Luck", "Insanity"][i]
						+ "   "
						+ str(1 + int(g.s.skills[i] / 10))
					)
				)
			for i in 5:
				txt(
					340,
					176 + i * 33,
					("✓ " if i + 5 in g.s.issues else "• ") + g.Chapter.SIDE[i],
					15,
					"80e6d8"
				)
		"Times":
			for i in 5:
				var idx = i + sheet * 5
				box(70, 74 + i * 58, 656, 50, PAPER)
				box(80, 80 + i * 58, 43, 38, INK)
				if idx in g.s.issues:
					txt(88, 106 + i * 58, "FM", 17, GOLD)
					txt(137, 105 + i * 58, g.Chapter.ISSUES[idx], 17, INK)
				else:
					box(140, 92 + i * 58, 390, 12, "716674")


func hud():
	if g.flash > 0:
		box(0, 0, 800, 450, "ef393940")
	box(10, 10, 193, 82, "241d39e6")
	for i in 2:
		txt(19, 31 + i * 22, ["HP", "STA"][i], 13)
		box(55, 19 + i * 22, 136, 13, "523952")
		box(55, 19 + i * 22, 1.36 * [g.s.hp, g.s.energy][i], 13, ["ff6660", "63dfab"][i])
	txt(19, 81, "$" + str(g.s.cash), 18, GOLD)
	txt(87, 81, "★".repeat(g.s.stars) + "☆".repeat(5 - g.s.stars), 18, GOLD)
	box(211, 10, 270, 61, "241d39e6")
	txt(222, 32, g.Chapter.TITLES[g.Chapter.chapter(g.s.step)], 15, GOLD)
	txt(222, 55, g.Chapter.TASKS[g.s.step] if g.s.room < 0 else g.park.SIGNS[g.s.room], 14)
	box(652, 10, 137, 126, INK)
	if g.s.room < 0:
		var origin = Vector2(658, 15)
		box(658, 15, 125, 115, "51835a")
		for point in g.park.doors:
			draw_rect(Rect2(origin + point * .16 - Vector2(5, 4), Vector2(10, 5)), Color(PAPER))
		for i in 5:
			if i + 5 not in g.s.issues:
				draw_circle(
					origin + (g.crowd[9].pos if i == 3 and g.s.delivery else g.side_pos(i)) * .16,
					3,
					Color.CYAN
				)
		if g.event >= 0:
			draw_circle(origin + g.event_pos * .16, 3, Color.ORANGE_RED)
		if g.target() != Vector2.ZERO:
			draw_circle(origin + g.target() * .16, 6, Color(GOLD))
		draw_circle(origin + g.p * .16, 4, Color.WHITE)
	if g.s.stars:
		txt(214, 94, "Pursuit • " + str(ceil(g.heat)) + "s", 16, GOLD)
	if g.notice > 0:
		box(54, 141, 692, 34, INK)
		txt(68, 164, g.message, 16)
	var text = g.s.hand + "  " + str(g.s.uses) if g.s.hand != "" else ""
	if g.car >= 0:
		text = g.Vehicle.TYPES[g.car][0] + "   " + str(g.s.condition[g.car]) + " HP"
	if g.flags:
		text += "  Flags " + str(g.flags) + "/3   " + str(ceil(g.race)) + "s"
	if g.dash > 0:
		text += "   Dash " + str(ceil(g.dash)) + "s"
	if text != "":
		box(215, 397, 300, 32, INK)
		txt(227, 419, text)
	draw_circle(Vector2(108, 339), 74, Color("242039aa"))
	draw_circle(Vector2(108, 339) + stick * 49, 29, Color("ffedb6ca"))
	for key in BUTTONS:
		if g.car >= 0 and key not in ["Use", "Bag", "Pause"]:
			continue
		var pt = BUTTONS[key]
		var title = g.context()[0] if key == "Use" else key
		if title == "Walk to red mat":
			title = "Mat ↓"
		if title == "":
			title = "Use"
		draw_circle(pt, 34, Color("242039d8"))
		draw_circle(pt, 32, Color(GOLD if key == "Use" else "81dbbb"), false, 2)
		txt(pt.x - title.length() * 3.9, pt.y + 5, title, 14)
