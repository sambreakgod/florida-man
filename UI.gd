extends Node2D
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
var stick_id = -2
var bag_page = 0
var previous = "title"
var field
var sheet = 0
var menu_message = ""
const SHOPS = ["Shop", "Second-hand", "Dealership", "Furnishings"]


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
	reset_touch()
	if next != page:
		bag_page = 0
		menu_message = ""
	for child in get_children():
		child.hide()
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
		"Work", "Arena", "Fish":
			var choices = g.Legend.JOBS.keys() if page == "Work" else (
				["Arm wrestling", "Fighting tournament"] if page == "Arena" else ["Fishing"]
			)
			if page == "Work":
				choices.append_array([
					"Mower race", "Junk collecting", "Residents' cookout", "The midnight interview"
				])
			for i in choices.size():
				var title = choices[i]
				var reason = g.legend.availability(g, title)
				var label = title if reason == "" else title + "  •  " + availability_label(reason)
				button(label, 70 + i % 2 * 334, 82 + (i / 2) * 55, func():
					if g.legend.start(g, title):
						open("play")
					else:
						menu_message = g.message
						queue_redraw()
				, 322)
			if !g.legend.run.is_empty():
				button("Abandon current activity", 70, 377, func():
					g.legend.cancel(g, "Activity abandoned.")
					open(page)
				, 280)
			button("Close", 481, 377, func(): open("play"))
		"Home":
			button("Rest", 85, 121, func():
				g.rest_at_home()
				menu_message = g.message
				queue_redraw()
			)
			button("Store items", 85, 185, func(): open("Deposit"))
			button("Retrieve items", 85, 249, func(): open("Withdraw"))
			for i in g.s.furniture.size():
				var item = g.s.furniture[i]
				var installed = item not in g.s.stored_furniture
				button(item + ("  ✓" if installed else "  • Stored"), 376, 101 + i * 49, func():
					menu_message = "" if g.toggle_furniture(item) else "Retrieve items before storing the lockbox."
					open("Home")
				, 332, 38)
			button("Close", 275, 377, func(): open("play"))
		"Bag", "Deposit", "Withdraw", "Shop", "Second-hand", "Dealership", "Furnishings":
			trade_page()
		"Statistics", "Times":
			button("Back", 275, 375, func(): open("Pause"))
			if page == "Times":
				button(
					"Next issue",
					550,
					375,
					func():
						sheet = (sheet + 1) % maxi(2, ceili((10 + g.s.headlines.size()) / 5.0))
						open(page),
					175
				)


func cycle(i, count):
	g.s.look[i] = (g.s.look[i] + 1) % count
	open(page)


func availability_label(reason):
	if reason.begins_with("Available again"):
		return reason.get_slice(" ", 3)
	if reason.begins_with("Requires"):
		return reason.trim_suffix(".")
	return "Unavailable"


func shop_items():
	match page:
		"Shop":
			return ["Chips", "Soda", "Bat", "Boots", "Shirt", "Boiled peanuts", "Key lime pie"]
		"Second-hand":
			return ["Practice paddle", "Rubber mallet", "Work jacket", "Sun hat", "Deck shoes"]
		"Dealership":
			return ["Pickup", "Golf cart", "Utility buggy"]
		"Furnishings":
			return ["Awning"] + g.Legend.FURNITURE.keys()
	return []


func trade_page():
	var buying = page in SHOPS
	var items = shop_items() if buying else (g.s.storage.keys() if page == "Withdraw" else g.s.bag.keys())
	var rows = 3 if buying else 4
	var per_page = rows * 2
	bag_page = clampi(bag_page, 0, maxi(0, (items.size() - 1) / per_page))
	if buying:
		for i in SHOPS.size():
			var tab = SHOPS[i]
			button(tab, 70 + i * 166, 68, func(): open(tab), 160, 32).disabled = tab == page
	var visible_items = items.slice(bag_page * per_page, (bag_page + 1) * per_page)
	for i in visible_items.size():
		var item = visible_items[i]
		var x = 72 + i % 2 * 335
		var y = (123 if buying else 93) + (i / 2) * 56
		var title = item
		if buying:
			var owned = item in g.s.owned or item in g.s.furniture or (item == "Awning" and g.s.home)
			title += "   " + ("Owned" if owned else "$%d" % g.price(item))
			button(title, x, y, func(): select_item(item), 311).disabled = owned
			if item in g.Legend.FURNITURE:
				button_hint(g.Legend.FURNITURE[item], x, y + 42)
		else:
			var count = g.s.storage[item] if page == "Withdraw" else g.s.bag[item]
			title += "   ×%d" % count
			button(title, x, y, func(): select_item(item), 208 if page == "Bag" else 311)
			if page == "Bag":
				button("Sell $%d" % g.sale_value(item), x + 215, y, func():
					g.use(item, true)
					open(page)
				, 100)
	if items.size() > per_page:
		button("More", 574, 377, func():
			bag_page = (bag_page + 1) % ceili(items.size() / float(per_page))
			open(page)
		, 145)
	var back = "Home" if page in ["Deposit", "Withdraw"] else "play"
	button("Close" if back == "play" else "Back", 275, 377, func(): open(back))
	if page == "Second-hand":
		button("Sell from bag", 72, 377, func(): open("Bag"), 176)
	if page == "Bag" and g.s.room == 12:
		button("Back to shops", 72, 377, func(): open("Second-hand"), 176)


func button_hint(value, x, y):
	var hint = Label.new()
	hint.text = value
	hint.position = Vector2(x + 9, y)
	hint.add_theme_font_size_override("font_size", 12)
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)


func select_item(item):
	menu_message = ""
	if page in SHOPS:
		menu_message = "Purchased " + item if g.buy(item) else "You need more cash."
	elif page in ["Deposit", "Withdraw"]:
		if !g.transfer(item, page == "Deposit"):
			menu_message = "Storage is full."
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
			if g.legend.tournament_action(g, "Dodge"):
				return
			if g.car < 0 and g.dodge <= 0 and g.s.energy >= 18:
				g.dodge = .18
				g.s.energy -= 18
		"Bag", "Pause":
			open(action)


func reset_touch():
	touches.clear()
	stick = Vector2.ZERO
	stick_id = -2


func _notification(what):
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		reset_touch()


func move_stick(point):
	var raw = ((point - Vector2(108, 339)) / 52).limit_length()
	stick = raw.normalized() * maxf(0, (raw.length() - .12) / .88)


func _input(e):
	if e is InputEventKey and e.pressed and !e.echo:
		if e.keycode == KEY_ESCAPE and page in ["Bag", "Pause", "Statistics", "Times", "Home", "Deposit", "Withdraw", "Work", "Arena", "Fish"] + SHOPS:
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
			if id == stick_id:
				stick = Vector2.ZERO
				stick_id = -2
			touches.erase(id)
			return
		for key in BUTTONS:
			if g.car >= 0 and key not in ["Use", "Bag", "Pause"]:
				continue
			if BUTTONS[key].distance_to(e.position) < 36:
				touches[id] = key
				trigger(key)
				return
		if stick_id == -2 and e.position.distance_to(Vector2(108, 339)) < 99:
			touches[id] = "stick"
			stick_id = id
			move_stick(e.position)
		elif id == -1:
			g.face = g.art.aim(e.position)
			trigger("Hit")
	if (
		(e is InputEventScreenDrag and touches.get(e.index) == "stick")
		or (e is InputEventMouseMotion and touches.get(-1) == "stick")
	):
		move_stick(e.position)


func _draw():
	if page == "play":
		hud()
		return
	if page == "title":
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
	if page != "create":
		box(0, 0, 800, 450, "211f38")
	box(50, 54, 700, 3, "4caa99")
	txt(
		70,
		40,
		{"create": "NEW RESIDENT", "Times": "THE FLORIDA TIMES", "Work": "COMMUNITY BOARD", "Arena": "REC COURT", "Fish": "FISHING DOCK", "Deposit": "STORE ITEMS", "Withdraw": "RETRIEVE ITEMS", "Shop": "MART"}.get(page, page.to_upper()),
		26,
		GOLD
	)
	match page:
		"create":
			txt(320, 98, "Name")
		"Settings":
			txt(110, 240, "WASD move / steer    Shift sprint    Space dodge    E use")
			txt(110, 272, "J hit    K kick    Q throw    I inventory    Esc pause")
		"Shop", "Second-hand", "Dealership", "Furnishings":
			txt(74, 325, "$%d    %s" % [g.s.cash, menu_message])
		"Bag":
			txt(74, 80, "$%d    %s    Tap to use or equip" % [g.s.cash, g.s.hand])
			txt(74, 345, "Equipped   " + str(g.s.gear))
		"Work", "Arena", "Fish":
			if page != "Work":
				txt(76, 245, "At the marker, press the action when the cue says NOW.")
				txt(76, 277, "One attempt per cue. Three misses end fishing or arm wrestling.")
				if page == "Arena":
					txt(76, 306, "In the tournament, alternate Hit and Dodge as prompted.")
			txt(76, 365, menu_message)
		"Home", "Deposit", "Withdraw":
			var count = g.storage_count()
			txt(75, 83, "Storage   %d / %d" % [count, g.storage_capacity()])
			txt(75, 354, menu_message)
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
				var rank = g.rank(i)
				var y = 169 + i * 32
				txt(90, y, "%s  %d" % [g.Legend.ATTRIBUTES[i], rank])
				txt(90, y + 14, g.Legend.EFFECTS[i], 10, "80e6d8")
				var start_xp = g.Legend.threshold(rank)
				var progress = 1.0 if rank == 10 else (
					(g.s.attribute_xp[i] - start_xp) / (g.Legend.threshold(rank + 1) - start_xp)
				)
				box(240, y - 11, 70, 8, "523952")
				box(240, y - 11, 70 * progress, 8, "63dfab")
			for i in 5:
				txt(
					340,
					176 + i * 33,
					("✓ " if i + 5 in g.s.issues else "• ") + g.Chapter.SIDE[i],
					15,
					"80e6d8"
				)
		"Times":
			var collected = 0
			for key in g.s.headlines:
				collected += int(key.begins_with("legend_"))
			txt(73, 363, "Local Legend collection   %d / 20" % collected, 14, GOLD)
			for i in 5:
				var idx = i + sheet * 5
				box(70, 74 + i * 58, 656, 50, PAPER)
				box(80, 80 + i * 58, 43, 38, INK)
				if idx >= 10 and idx - 10 < g.s.headlines.size():
					txt(88, 106 + i * 58, "FM", 17, GOLD)
					txt(137, 105 + i * 58, g.s.headlines.values()[idx - 10], 13, INK)
				elif idx in g.s.issues:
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
	for i in 5:
		var star = PackedVector2Array()
		for corner in 10:
			var offset = Vector2.UP.rotated(corner * TAU / 10) * (8.6 if corner % 2 == 0 else 4)
			star.append(Vector2(95 + 21 * i, 75) + offset)
		if i < g.s.stars:
			draw_colored_polygon(star, Color(GOLD))
		star.append(star[0])
		draw_polyline(star, Color(GOLD), 1.2, true)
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
		if !g.legend.run.is_empty():
			draw_circle(origin + g.legend.point() * .16, 4, Color("e6a4ff"))
		elif g.s.step >= 4:
			for hub in [g.Legend.BOARD, g.Legend.ARENA, g.Legend.POND, g.Legend.TRADE, g.Legend.MOTORS]:
				draw_circle(origin + hub * .16, 3, Color("e6a4ff"))
		draw_circle(origin + g.p * .16, 4, Color.WHITE)
	box(211, 71, 265 if g.s.stars else 65, 28, "241d39e6")
	var minutes = int(g.s.world_time * 4)
	txt(222, 93, "%02d:%02d" % [minutes / 60, minutes % 60], 16, GOLD)
	if g.s.stars:
		txt(284, 93, "%s • %ds" % [g.DISPATCH[g.s.stars], ceili(g.heat)], 15, GOLD)
	if !g.legend.run.is_empty() and g.s.room < 0:
		box(207, 108, 430, 28, INK)
		var waiting = g.legend.run.title == "Mower race" and g.legend.run.index == 0
		var timer = "" if waiting else "  %ds" % ceili(g.legend.run.timer)
		txt(217, 127, g.legend.instructions(g) + timer, 13, "e6a4ff")
	if g.notice > 0:
		var font = ThemeDB.fallback_font
		var size = 16
		while (
			size > 11
			and font.get_string_size(g.message, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > 664
		):
			size -= 1
		box(54, 141, 692, 34, INK)
		txt(68, 163, g.message, size)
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
		if title == "Help":
			title = g.EVENTS[g.event][1].split(" ")[0]
		if title == "Walk to red mat":
			title = "Mat ↓"
		if title == "":
			title = "Use"
		draw_circle(pt, 34, Color("a4474e" if key in touches.values() else "242039d8"))
		draw_circle(pt, 32, Color(GOLD if key == "Use" else "81dbbb"), false, 2)
		txt(pt.x - title.length() * 3.9, pt.y + 5, title, 14)
