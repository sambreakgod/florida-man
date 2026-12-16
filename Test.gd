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
	await test_legend()
	check(test_miniatures() == true, "miniature suite completed")
	g.audio.stop()
	await create_timer(.25).timeout
	print(count, " checks, ", failures, " failures")
	quit(int(failures > 0))


func press(label):
	for child in g.ui.get_children():
		if child is Button and child.visible and child.text.begins_with(label) and !child.disabled:
			child.pressed.emit()
			return true
	return false


func complete_route(title):
	var steps = g.legend.run.points.size()
	for i in steps:
		g.p = g.legend.point()
		if title in ["Lawn mowing", "Mower race"]:
			g.engine.speed = 55
			g.legend.tick(g, .016)
		else:
			if title == "Alligator relocation":
				g.legend.run.gator = g.p
			g.interact()
			if title == "Handyman jobs":
				g.legend.tick(g, 2.5)
	return g.legend.run.is_empty()


func play_timing_round(title, first_beat = 0):
	var beats = g.legend.rounds()
	g.p = g.legend.point()
	for i in beats:
		g.legend.run.age = 2.0 * (i + first_beat) + 1.22 - g.legend.run.cue_offset
		if title == "Fighting tournament":
			g.ui.trigger("Hit" if i % 2 == 0 else "Dodge")
		else:
			g.ui.trigger("Use")
	return g.legend.run.is_empty()


func test_legend():
	var legacy = g.Chapter.fresh()
	for key in g.Legend.defaults():
		legacy.erase(key)
	legacy.skills = [36, 28, 8, 40, 14, 6]
	legacy.cars.resize(2)
	legacy.condition.resize(2)
	legacy.headlines = {"legacy": "Park news"}
	legacy.step = 11
	legacy.owned = ["Mower"]
	g.start(legacy)
	check(g.s.attribute_xp == [36.0, 28.0, 0.0, 40.0, 0.0, 14.0], "legacy counters migrate once")
	check(g.s.cars.size() == 4 and g.s.cars[0] == legacy.cars[0], "legacy vehicle positions")
	check(g.s.headlines.has("legacy") and g.s.owned == ["Mower"], "legacy headlines and ownership")
	check(!g.legend.start(g, "Residents' cookout"), "respect gates cookout")
	check(!g.legend.start(g, "The midnight interview"), "infamy gates interview")
	g.p = g.Legend.BOARD
	g.interact()
	check(g.ui.page == "Work" and press("Lawn mowing"), "start a job at the community board")
	check(!g.legend.start(g, "Food delivery"), "one active job")
	g.car = 0
	g.p = g.legend.point()
	var reward_before = g.s.cash
	check(complete_route("Lawn mowing") and g.s.cash > reward_before, "mowing route pays")
	g.car = -1
	check(!g.legend.start(g, "Lawn mowing"), "completed job cooldown")
	g.legend.tick(g, 75.1)
	check(g.legend.start(g, "Lawn mowing") and g.legend.run.tier == 2, "higher job difficulty")
	g.legend.cancel(g, "Test cancellation")
	for title in g.Legend.JOBS:
		if title == "Lawn mowing":
			continue
		check(g.legend.start(g, title), "accept " + title)
		check(g.legend.run.points.all(func(at): return g.park.clear(at, 5)), title + " markers clear")
		if title == "Alligator relocation":
			g.p = g.legend.point() - Vector2(4, 0)
			var before = g.legend.run.gator
			g.legend.tick(g, .5)
			check(g.legend.run.index == 0, "escort waits at checkpoint")
			g.p += Vector2(20, 0)
			g.legend.tick(g, .25)
			check(g.legend.run.gator.distance_to(g.p) < before.distance_to(g.p), "gator follows")
		check(complete_route(title) and g.s.work[title] == 1, "finish " + title)
	check(g.s.bag.has("Rubbish bag") and g.s.bag.has("Scrap metal"), "salvage inventory")
	g.s.cooldowns.erase("Food delivery")
	g.s.work["Food delivery"] = 2
	g.legend.start(g, "Food delivery")
	check(g.legend.run.complication and g.legend.run.points.size() == 5, "complication adds a stop")
	g.legend.tick(g, 120)
	check(g.legend.run.is_empty() and g.s.work["Food delivery"] == 2, "job timeout gives no credit")
	check(g.legend.start(g, "Mower race"), "race contract")
	g.legend.tick(g, 20)
	check(g.legend.run.index == 0, "race timer waits for starting line")
	g.car = 0
	check(complete_route("Mower race") and g.s.headlines.has("legend_06"), "mower race finish")
	g.car = -1
	check(g.legend.start(g, "Junk collecting") and complete_route("Junk collecting"), "junk route")
	for title in ["Fishing", "Arm wrestling", "Fighting tournament"]:
		var hub = g.Legend.POND if title == "Fishing" else g.Legend.ARENA
		g.p = hub
		g.interact()
		check(press(title), "start " + title + " through its venue")
		if title == "Fighting tournament":
			g.p = g.legend.point()
			g.legend.run.age = 1.2
			g.ui.trigger("Dodge")
			check(g.legend.run.score == 0 and g.legend.run.guard < 44, "wrong tournament move loses guard")
		check(play_timing_round(title, int(title == "Fighting tournament")), "complete " + title)
	check(g.s.bag.has("Bluegill") or g.s.bag.has("Golden bass"), "fish enters bag")
	# Exercise the rare catch branch with a fixed engine RNG stream.
	seed(817)
	for i in 50:
		if g.s.headlines.has("legend_13"):
			break
		g.s.cooldowns.erase("Fishing")
		g.legend.start(g, "Fishing")
		play_timing_round("Fishing")
	check(g.s.headlines.has("legend_13"), "rare catch headline")
	g.s.respect = 24
	g.s.infamy = 38
	g.talk(7)
	check("sheriff" in g.message, "mixed reputation dialogue")
	var npc = g.crowd[7]
	npc.pos = Vector2(400, 190)
	g.p = Vector2(407, 190)
	var original_gap = npc.pos.distance_to(g.p)
	npc.tick(g, .2)
	check(npc.pos.distance_to(g.p) > original_gap, "infamous player gets extra space")
	for title in ["Residents' cookout", "The midnight interview"]:
		check(g.legend.start(g, title) and complete_route(title), "reputation encounter " + title)
		check(!g.legend.start(g, title), "reputation encounter is one-off")
	g._physics_process(.016)
	g.s.cash = 2000
	g.p = g.Legend.TRADE
	g.interact()
	check(g.ui.page == "Second-hand" and press("Work jacket"), "second-hand storefront")
	g.use("Work jacket")
	check(g.s.gear[1] == "Work jacket", "equip added clothing")
	check(press("Rubber mallet"), "buy additional weapon")
	g.use("Rubber mallet")
	check(g.s.hand == "Rubber mallet" and g.s.uses == 8, "additional weapon equips")
	g.ui.open("play")
	g.p = g.Legend.MOTORS
	g.interact()
	check(g.ui.page == "Dealership" and press("Golf cart") and press("Utility buggy"), "dealership purchases")
	g.ui.open("play")
	g.p = g.vehicle(2)
	g.interact()
	check(g.car == 2 and !g.s.stars, "drive owned golf cart")
	g.exit_car()
	g.buy("Key lime pie")
	g.s.hp = 25
	g.use("Key lime pie")
	check(g.s.hp == 70, "new food restores HP")
	for item in g.Legend.FURNITURE:
		check(g.buy(item) and !g.buy(item), "furniture purchase and duplicate protection " + item)
	g.add_item("Old hubcap")
	var cash = g.s.cash
	g.use("Old hubcap", true)
	check(g.s.cash == cash + 9, "collectible resale value")
	g.p = g.park.doors[0]
	g.interact()
	g.interact()
	check(g.ui.page == "Home" and g.storage_capacity() == 24, "home menu and lockbox")
	check(press("Rest") and g.s.hp == 100, "couch recovery")
	var sodas = g.s.bag.Soda
	press("Rest")
	check(g.s.bag.Soda == sodas, "fridge restricted to one soda per day")
	check(press("Store items") and press("Soda") and g.s.storage.Soda == 1, "store inventory from UI")
	g.ui.open("Home")
	check(press("Neon flamingo") and "Neon flamingo" not in g.room.installed, "remove decoration")
	check(press("Neon flamingo") and "Neon flamingo" in g.room.installed, "reinstall decoration")
	check(press("Retrieve items") and press("Soda") and g.s.storage.is_empty(), "retrieve inventory from UI")
	g.s.storage["Scrap metal"] = 24
	check(!g.transfer("Soda", true) and !g.toggle_furniture("Lockbox"), "capacity and lockbox guards")
	var saved_xp = g.s.attribute_xp.duplicate()
	for i in 6:
		g.Legend.gain(g.s, i, 300)
		check(g.s.daily_xp[i] <= g.Legend.GROWTH_LIMIT and g.s.attribute_xp[i] <= saved_xp[i] + 24, "attribute cap %d" % i)
	g.s.world_time = g.DAY_LENGTH - .01
	g.ui.open("play")
	g._physics_process(.03)
	check(g.s.daily_xp == [0.0, 0.0, 0.0, 0.0, 0.0, 0.0] and g.s.park_day == 1, "daily growth refresh")
	g.rest_at_home()
	check(g.s.bag.Soda == sodas + 1, "fridge refreshes")
	var collected = 0
	for key in g.s.headlines:
		collected += int(key.begins_with("legend_"))
	check(collected == 20, "all twenty collectible editions")
	g.save_game()
	g.start(g.Chapter.read_game(g.save_path))
	check(g.s.room == 0 and g.s.storage["Scrap metal"] == 24 and g.s.furniture.size() == 5, "property save round trip")
	check(g.s.work.has("Handyman jobs") and g.s.owned.has("Utility buggy") and g.s.headlines.has("legend_19"), "job, ownership and headline save round trip")
	check(g.s.legend_version == 3 and g.s.attribute_xp[0] > 36 and g.s.park_day == 1, "attribute save round trip")
	for page in ["Work", "Arena", "Fish", "Statistics", "Furnishings", "Times"]:
		g.ui.open(page)
		await process_frame


func test_miniatures():
	var state = g.Chapter.fresh()
	state.step = 11
	state.owned = ["Mower", "Pickup", "Golf cart", "Utility buggy"]
	state.location = [360, 190]
	g.start(state)
	var art = g.art
	check(art.camera.projection == Camera3D.PROJECTION_ORTHOGONAL, "fixed orthographic view")
	var direction = Vector2(3, -4).normalized()
	var screen = art.project(g.p + direction * 30)
	check(art.aim(screen).is_equal_approx(direction), "inverse projection preserves click direction")
	check(art.project(g.p + Vector2.DOWN).y > art.project(g.p).y, "south stays down on screen")
	var snapshot = var_to_bytes(g.s)
	g.update_view()
	check(var_to_bytes(g.s) == snapshot, "view refresh preserves save state")
	var feet = art.actors[-1][0].position
	check(art.camera.unproject_position(feet).distance_to(art.project(g.p)) < 2, "player stays over collision point")
	g.p = g.park.doors[1] - Vector2(0, 59)
	g.camera = g.p
	g.update_view()
	check(!art.buildings[1].visible and art.actors[-1][0].visible, "roof cutaway reveals player")
	g.p = g.park.doors[1] + Vector2(0, 17)
	g.camera = g.p
	g.update_view()
	check(art.buildings[1].visible, "roof returns on approach to door")
	var buck = g.crowd[0]
	buck.pos = g.p + Vector2.RIGHT * 22
	buck.mode = g.Resident.Mode.DOWN
	buck.timer = 4.35
	g.update_view()
	check(absf(art.actors[0][0].rotation.x) > 1.3, "knockdown animates resident")
	var facing = art.camera.basis
	for car in 4:
		g.car = car
		g.camera = g.vehicle(car)
		g.p = g.camera
		g.engine.facing = Vector2.LEFT
		g.update_view()
		var obj = art.props[30 + car][0]
		check(obj.visible and obj.basis.z.is_equal_approx(Vector3.LEFT), "steering aligns model %d" % car)
		check(art.camera.basis == facing, "vehicle leaves top-down axes fixed %d" % car)
	g.car = -1
	g.s.room = 0
	g.s.furniture = g.Legend.FURNITURE.keys()
	g.p = Vector2(200, 145)
	g.update_view()
	check(art.room_model.visible and !art.outdoors.visible, "interior replaces outdoor models")
	g.s.room = -1
	g.p = g.Legend.POND
	g.camera = g.p
	g.update_view()
	check(!art.room_model.visible and art.outdoors.visible, "outdoor view restored")
	return true
