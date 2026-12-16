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
	g.audio.stop()
	await create_timer(.25).timeout
	print(count, " checks, ", failures, " failures")
	quit(int(failures > 0))
