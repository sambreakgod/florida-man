extends SceneTree
var failures = 0
var count = 0
var g


func check(ok, description):
	count += 1
	if !ok:
		failures += 1
		printerr("FAIL ", description)


func _initialize():
	run.call_deferred()


func run():
	seed(42)
	g = load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.save_path = "user://test-park.dat"
	await process_frame
	g.ui.open("create")
	await process_frame
	g.ui.cycle(0, 3)
	g.start(g.s)
	g.set_physics_process(false)
	await process_frame
	check(g.s.look[0] == 1 and g.s.cash == 50, "creation")
	var touch = InputEventScreenTouch.new()
	touch.position = Vector2(163, 339)
	touch.pressed = true
	g.ui._input(touch)
	var x = g.p.x
	for n in 10:
		g._physics_process(1.0 / 60)
	check(g.p.x > x, "touch movement")
	touch.pressed = false
	g.ui._input(touch)
	check(g.slide(Vector2(110, 122), Vector2(0, -5)) == Vector2(110, 122), "trailer collision")
	g.p = Vector2(110, 128)
	g.interact()
	check(g.s.room == 0 and g.s.step == 1, "home")
	await process_frame
	g.p.y = 175
	g.interact()
	g.p = g.crowd[0].pos
	g.interact()
	check(g.s.step == 2 and g.s.issues == [0], "Buck")
	g.p = g.vehicle(0)
	g.interact()
	check(g.car == 0, "mower")
	for n in 160:
		g.engine.drive(g, Vector2.RIGHT, 1.0 / 60)
		g.drive_checks(1.0 / 60)
	check(g.s.step == 4, "mowing")
	g.interact()
	g.p = g.SPOTS[0]
	g.interact()
	check(g.s.hand == "Chair" and g.s.step == 5, "prop")
	g.face = Vector2.RIGHT
	g.strike("Throw")
	for i in 20:
		g.outdoors(.016)
	check(g.s.step == 6, "remote")
	g.p = Vector2(95, 330)
	g.attack = 0
	g.strike("Kick")
	check(g.s.step == 7 and g.s.stars == 1, "dispute")
	g.crime()
	check(g.crowd.size() == 17 and g.s.stars == 2, "reinforcements")
	g.p = g.crowd[2].pos
	g.outdoors(.016)
	check(g.s.record == 1 and g.s.room == 13, "arrest")
	g.p.y = 170
	g.interact()
	check(g.s.step == 8, "release")
	for flag in g.Chapter.FLAGS:
		g.p = flag
		g.outdoors(.016)
	g.p = g.crowd[0].pos
	g.attack = 0
	g.strike("Hit")
	g.interact()
	check(g.s.step == 11 and g.s.issues.size() == 5, "champion")
	var state = g.Chapter.read_game(g.save_path)
	check(state.step == 11 and state.record == 1 and state.memory.has("Buck"), "autosave")
	g.start(state)
	g.p = g.side_pos(0)
	g.interact()
	g.p = g.vehicle(0)
	g.interact()
	g.p = g.SIDES[1]
	g.drive_checks(.016)
	g.p = Vector2(638, 360)
	g.drive_checks(.016)
	g.exit_car()
	for i in [2, 3, 4]:
		g.p = g.SIDES[i]
		g.interact()
	g.p = g.crowd[9].pos
	g.interact()
	g.p = g.park.doors[12]
	g.outdoors(.016)
	check(g.s.issues.size() == 10, "errands " + str(g.s.issues))
	var cash = g.s.cash
	g.hurt(200)
	check(g.s.hp == 100 and g.s.cash == cash, "respawn")
	g.buy("Boots")
	g.use("Boots")
	check(g.s.gear[0] == "Boots", "gear")
	g.buy("Pickup")
	g.p = g.vehicle(1)
	g.interact()
	check(g.car == 1 and !g.s.stars, "pickup")
	g.exit_car()
	g.ui.trigger("Dodge")
	check(g.dodge > 0 and g.s.energy < 100, "dodge")
	g.event_time = 0
	g.outdoors(.016)
	check(g.event >= 0, "event")
	for page in ["Pause", "Settings", "Bag", "Shop", "Statistics", "Times", "play"]:
		g.ui.open(page)
		await process_frame
	g.s.issues.erase(9)
	g.outdoors(.016)
	check(6 not in g.s.removed, "lost trolley recovery")
	g.crime()
	g.crime()
	g.save_game()
	g.start(g.Chapter.read_game(g.save_path))
	check(g.crowd.size() == 17 and g.s.stars == 2, "reload pursuit")
	g.heat = .01
	g.outdoors(.02)
	check(!g.s.stars, "escape")
	check(g.district_available(0) and !g.district_available(1), "free chapter")
	g.s.stars = 0
	g.s.hp = 40
	g.use("Chips")
	check(g.s.hp == 70, "consumable")
	g.p = g.park.doors[12]
	g.interact()
	check(g.ui.page == "Shop", "store entry")
	g.ui.select_item("Soda")
	check(g.s.bag.Soda == 2, "stack purchase")
	g.use("Soda", true)
	check(g.s.bag.Soda == 1, "sell")
	g.ui.open("play")
	g.p.y = 180
	g.interact()
	g.event = 3
	g.event_pos = g.p
	g.interact()
	# The door can take priority at identical coordinates.
	if g.s.room >= 0:
		g.p.y = 180
		g.interact()
	g.p = Vector2(350, 190)
	g.event_pos = g.p
	g.interact()
	check(g.event == -1, "event intervention")
	# Load a save structured exactly like 0.1 and keep its existing fields.
	var legacy = g.Chapter.fresh()
	for key in ["world_time", "headlines", "broken_props"]:
		legacy.erase(key)
	legacy.cash = 127
	legacy.issues = [0, 5]
	legacy.step = 2
	g.start(legacy)
	check(g.s.cash == 127 and g.s.issues == [0, 5] and g.s.step == 2, "legacy progress")
	check(
		g.s.has("world_time") and g.s.headlines.is_empty() and g.s.broken_props.is_empty(),
		"legacy defaults"
	)
	g.s.world_time = g.DAY_LENGTH - .01
	g._physics_process(.03)
	check(g.s.world_time < .1 and g.phase() == 2, "clock rolls over")
	var path = g.park.route(Vector2(110, 145), Vector2(110, 48))
	check(path.size() > 8, "route detours around trailer")
	check(Array(path).all(func(point): return g.park.clear(point, 6)), "route stays clear")
	g.room.configure(0)
	var first_layout = g.room.furniture.duplicate()
	g.room.configure(1)
	check(
		first_layout != g.room.furniture and g.room.clear(Vector2(200, 175), 5),
		"interior layout and exit"
	)
	var drawn = {}
	for i in g.EVENTS.size():
		drawn[g.encounters.next()] = true
	check(drawn.size() == 15, "encounter deck includes all fifteen")
	for i in g.EVENTS.size():
		g.event = i
		var before = g.s.cash
		g.resolve_encounter(true)
		check(
			g.event == -1 and g.s.cash > before and g.s.headlines.has("help_%d" % i),
			"help encounter %d" % i
		)
	check(
		g.s.step == 2 and g.s.issues == [0, 5],
		"encounters leave story and errand identifiers intact"
	)
	g.p = Vector2(380, 350)
	for i in 3:
		g.crime()
	check(g.s.stars == 3 and g.crowd.size() == 18 and g.roadblock.has_area(), "three-star dispatch")
	var block = g.roadblock.get_center()
	check(g.slide(block - Vector2(12, 0), Vector2(12, 0)) != block, "roadblock collision")
	g.save_game()
	g.start(g.Chapter.read_game(g.save_path))
	check(
		g.s.stars == 3 and g.crowd.size() == 18 and g.s.headlines.has("help_14"),
		"reload three-star dispatch and headlines"
	)
	g.s.stars = 0
	g.outdoors(.016)
	check(g.crowd.size() == 15 and !g.roadblock.has_area(), "clear dispatch")
	g.p = g.SPOTS[8]
	var sodas = g.s.bag.Soda
	g.interact()
	check(g.s.hand == "Cooler" and g.s.bag.Soda == sodas + 1, "open and equip cooler")
	g.p = g.SPOTS[7] - Vector2(10, 0)
	g.face = Vector2.RIGHT
	g.strike("Hit")
	check(7 in g.s.broken_props and g.s.headlines.has("broken_7"), "break a new prop")
	g.s.step = 9
	g.p = Vector2(340, 190)
	g.crowd[0].pos = g.p + Vector2(10, 0)
	g.event = 3
	g.event_pos = g.crowd[0].pos
	g.attack = 0
	g.strike("Hit")
	check(g.s.step == 10 and g.event == 3 and !g.s.stars, "story duel wins overlapping encounter")
	g.s.step = 11
	g.event = -1
	g.p = Vector2(400, 190)
	for i in 3:
		g.crime()
	g.heat = .01
	g.outdoors(.02)
	check(g.s.stars == 0 and g.s.headlines.has("escape"), "escape three-star dispatch")
	var stick_touch = InputEventScreenTouch.new()
	stick_touch.index = 1
	stick_touch.position = Vector2(160, 339)
	stick_touch.pressed = true
	g.ui._input(stick_touch)
	var button_touch = InputEventScreenTouch.new()
	button_touch.index = 2
	button_touch.position = g.ui.BUTTONS.Run
	button_touch.pressed = true
	g.ui._input(button_touch)
	check(g.ui.axis().x > .8 and g.ui.held("Run"), "simultaneous joystick and sprint")
	button_touch.pressed = false
	g.ui._input(button_touch)
	check(g.ui.axis().x > .8 and !g.ui.held("Run"), "releasing action preserves steering")
	g.ui.reset_touch()
	check(g.ui.axis() == Vector2.ZERO and !g.ui.held("Run"), "focus recovery clears touch")
	g.audio.stop()
	await create_timer(.25).timeout
	print(count, " checks, ", failures, " failures")
	quit(int(failures > 0))
