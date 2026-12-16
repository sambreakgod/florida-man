extends Node2D
const Chapter = preload("res://Chapter.gd")
const Resident = preload("res://Resident.gd")
const Vehicle = preload("res://Vehicle.gd")
const Park = preload("res://Park.gd")
const UI = preload("res://UI.gd")
const Art = preload("res://Art.gd")
const Encounters = preload("res://Encounters.gd")
const ITEMS = {
	"Chair": [18, 4, 110],
	"Bin": [22, 3, 125],
	"Bat": [25, 9, 120],
	"Noodle": [12, 6, 160],
	"Blower": [16, 7, 200],
	"Pan": [24, 6, 100],
	"Trolley": [32, 3, 195],
	"Flamingo": [13, 3, 135],
	"Cooler": [24, 2, 170],
	"Traffic cone": [11, 5, 100],
	"Coconut": [19, 1, 150]
}
const GOODS = {
	"Chips": 6, "Soda": 4, "Bat": 20, "Boots": 25, "Shirt": 14, "Pickup": 80, "Awning": 45
}
const SPOTS = [
	Vector2(521, 602),
	Vector2(143, 140),
	Vector2(328, 275),
	Vector2(450, 414),
	Vector2(200, 390),
	Vector2(526, 575),
	Vector2(310, 480),
	Vector2(228, 220),
	Vector2(263, 467),
	Vector2(675, 360),
	Vector2(535, 661)
]
const SIDES = [
	Vector2(640, 232), Vector2(95, 360), Vector2(708, 473), Vector2(145, 645), Vector2(310, 480)
]
const EVENTS = Encounters.EVENTS
# Dispatch slots above three stars are reserved for later districts.
const DISPATCH = ["Clear", "Sheriff", "Patrol", "Roadblock and K9", "Tactical", "Task Force"]
const MAX_ACTIVE_STARS = 3
const DAY_LENGTH = 360.0
var encounters = Encounters.new()
var roadblock = Rect2()
var attack_kind = ""
var impact_at = Vector2.ZERO
var lighting = CanvasModulate.new()
const FULL_GAME_UNLOCKED = false
var installed_districts = [0]


func district_available(index):
	return (
		index == 0
		or (FULL_GAME_UNLOCKED and s.infamy >= index * 25 and index in installed_districts)
	)


var save_path = "user://park.dat"
var s = Chapter.fresh()
var park = Park.new()
var room = preload("res://Interior.tscn").instantiate()
var art = Art.new()
var ui = UI.new()
var engine = Vehicle.new()
var car = -1
var p = Vector2.ZERO
var face = Vector2.DOWN
var camera = Vector2.ZERO
var crowd = []
var clock = 0.0
var moving = false
var sprint = false
var dodge = 0.0
var attack = 0.0
var freeze = 0.0
var message = ""
var notice = 0.0
var heat = 0.0
var flash = 0.0
var bite = 0.0
var flags = 0
var race = 0.0
var dash = 0.0
var event = -1
var event_pos = Vector2.ZERO
var event_time = 12.0
var shot = {}
var audio = AudioStreamPlayer.new()
var hit_sounds = {}
var sound = true


func _ready():
	add_child(lighting)
	add_child(park)
	add_child(room)
	add_child(art)
	art.g = self
	var hud_layer = CanvasLayer.new()
	add_child(hud_layer)
	hud_layer.add_child(ui)
	ui.g = self
	add_child(audio)
	for kind in ["Hit", "Kick", "Throw"]:
		hit_sounds[kind] = make_hit_sound(kind)
	park.scale = Vector2(2, 2)
	room.scale = park.scale
	art.scale = park.scale
	park.hide()
	room.hide()
	ui.open("title")


func make_hit_sound(kind):
	var clip = AudioStreamWAV.new()
	var bytes = PackedByteArray()
	var frequency = {"Hit": 155.0, "Kick": 85.0, "Throw": 290.0}[kind]
	var noise = RandomNumberGenerator.new()
	noise.seed = 294
	for sample in 1600:
		var t = sample / 16000.0
		var envelope = pow(1 - sample / 1600.0, 2.5)
		var tone = sin(TAU * frequency * t * (1 - t * 3))
		var snap = noise.randf_range(-1, 1) * exp(-t * 50)
		bytes.append(int((tone * 65 + snap * 49) * envelope) & 255)
	clip.data = bytes
	clip.mix_rate = 16000
	return clip


func start(state):
	if !(state is Dictionary):
		return note("Could not read the save.")
	s = Chapter.fresh()
	s.merge(state, true)
	encounters.deck.clear()
	roadblock = Rect2()
	p = Vector2(s.location[0], s.location[1])
	if s.room < 0 and !park.clear(p, 5):
		var cell = park.closest_cell(p)
		p = Vector2(cell) * 12 if cell.x >= 0 else Vector2(110, 146)
	car = -1
	crowd.clear()
	for i in 15:
		var home = park.doors[i] + Vector2(28, 22)
		if i == 0:
			home = Vector2(172, 146)
		if i == 8:
			home = Vector2(130, 335)
		crowd.append(Resident.new(i, home))
	camera = p
	event = -1
	event_time = 12
	shot = {}
	flags = 0
	dash = 0
	heat = 10
	if s.stars:
		dispatch()
	attack = 0
	dodge = 0
	freeze = 0
	notice = 0
	ui.open("play")
	update_view()


func update_view():
	park.visible = s.room < 0 and ui.page not in ["title", "create"]
	room.configure(s.room)
	var light = clampf((sin((s.world_time / DAY_LENGTH - .25) * TAU) + .42) * 1.1, 0, 1)
	lighting.color = Color("647bb1").lerp(Color.WHITE, light) if park.visible else Color.WHITE
	room.visible = s.room >= 0 and ui.page not in ["title", "create"]
	park.position = -2 * camera.round() + Vector2(400, 225)
	art.position = park.position if s.room < 0 else Vector2.ZERO
	art.visible = park.visible or room.visible
	art.queue_redraw()
	ui.queue_redraw()


func phase():
	if s.world_time < 75 or s.world_time >= 255:
		return 2
	return 0 if s.world_time < 165 else 1


func publish(key, title):
	if !s.headlines.has(key):
		s.headlines[key] = title


func resolve_encounter(helped):
	var index = event
	var incident = EVENTS[index]
	event = -1
	if helped:
		s.cash += incident[5]
		s.respect += 1
		s.skills[4] += 1
		s.xp += 10
		match index:
			4, 14:
				s.condition[0] = mini(Vehicle.TYPES[0][4], s.condition[0] + 12)
			6, 11:
				add_item("Soda" if index == 6 else "Chips")
			2, 9:
				s.skills[1] += 3
		publish("help_%d" % index, "%s %s" % [s.name, incident[2]])
		note("%s: %s! +$%d" % [incident[1], incident[2], incident[5]])
	else:
		s.infamy += 1
		s.xp += 5
		publish(
			"chaos_%d" % index,
			"%s Accused of Turning %s Into a Contact Sport" % [s.name, incident[0]]
		)
		crime()
		note("Civic disruption! +1 infamy")


func save_game():
	s.location = [p.x, p.y]
	return Chapter.save_game(s, save_path)


func note(t):
	message = t
	notice = 3


func reward(index):
	if index in s.issues:
		return
	s.issues.append(index)
	s.cash += 25
	s.xp += 50
	s.infamy += 5
	s.respect += 2
	note("Extra! " + Chapter.ISSUES[index] + "   +$25")
	if !save_game():
		note("Save failed")


func advance():
	var before = Chapter.chapter(s.step)
	s.step += 1
	if before != Chapter.chapter(s.step):
		reward(before)


func slide(origin, delta_move, r = 5, police = false):
	var at = origin
	for offset in [Vector2(delta_move.x, 0), Vector2(0, delta_move.y)]:
		var next = at + offset
		if s.room >= 0:
			if room.clear(next, r):
				at = next
		elif (
			park.clear(next, r)
			and !(
				!police
				and s.stars == 3
				and roadblock.has_area()
				and roadblock.grow(r).has_point(next)
				and !roadblock.grow(r).has_point(at)
			)
		):
			at = next
	return at


func vehicle(i):
	return Vector2(s.cars[i][0], s.cars[i][1])


func target():
	match s.step:
		1, 9, 10:
			return crowd[0].pos
		2:
			return vehicle(0)
		3:
			for i in 3:
				if i not in s.grass:
					return Chapter.GRASS[i]
		8:
			return Chapter.FLAGS[flags]
	return Chapter.POINTS[s.step]


func context():
	if s.room >= 0:
		if s.room == 13 and s.get("jailed", false):
			return ["Release", 0] if p.y > 157 else ["Walk to red mat", 0]
		if p.y > 157:
			return ["Exit", 0]
		return ["Shop" if s.room == 12 else "Rest", 0]
	if car >= 0:
		return ["Exit", 0]
	var closest = ["", 0]
	var distance = 28
	var list = []
	for i in 2:
		list.append(["Ride", i, vehicle(i)])
	for i in 15:
		list.append(["Enter", i, park.doors[i]])
		if crowd[i].mode != Resident.Mode.DOWN:
			list.append(["Talk", i, crowd[i].pos])
	for i in SPOTS.size():
		if i not in s.removed and i not in s.broken_props:
			list.append(["Open" if i == 8 else "Grab", i, SPOTS[i]])
	for i in 4:
		if i + 5 not in s.issues and !(i == 3 and s.delivery):
			list.append(["Errand", i, side_pos(i)])
	if event >= 0:
		list.append(["Help", 0, event_pos])
	for item in list:
		var dist = p.distance_to(item[2])
		if dist < distance:
			distance = dist
			closest = item.slice(0, 2)
	return closest


func side_pos(i):
	return SIDES[i] + (Vector2(sin(clock * 2) * 26, 0) if i == 0 else Vector2.ZERO)


func interact():
	var action = context()
	var i = action[1]
	match action[0]:
		"Enter":
			if s.stars:
				return note("Lose the law first!")
			if i == 0 and s.step == 0:
				advance()
			s.room = i
			p = Vector2(200, 145)
			if i == 14:
				s.hp = 100
			if i == 12:
				ui.open("Shop")
		"Exit", "Release":
			if car >= 0:
				exit_car()
			else:
				p = park.doors[s.room] + Vector2(0, 14)
				s.room = -1
				s.jailed = false
				camera = p
				if s.step == 7:
					advance()
		"Shop":
			ui.open("Shop")
		"Rest":
			s.energy = 100
			note("Air conditioning! Stamina restored.")
		"Talk":
			talk(i)
		"Ride":
			if !s.condition[i]:
				s.condition[i] = Vehicle.TYPES[i][4]
				return note("Duct tape repair complete.")
			if i == 0 and s.step < 2:
				return note("Broken! Meet Buck first.")
			if i == 0 and s.step == 2:
				s.owned[0] = "Mower"
				advance()
				note("Buck lent you a spark plug. Cut the gold tufts!")
			if i == 1 and "Pickup" not in s.owned:
				crime()
			car = i
			p = vehicle(i)
			engine.speed = 0
		"Open":
			add_item("Soda")
			equip("Cooler")
			s.removed.append(i)
			note("Cooler opened. Soda in bag, cooler in hand.")
		"Grab":
			equip(ITEMS.keys()[i])
			s.removed.append(i)
			if s.step == 4:
				advance()
		"Errand":
			match i:
				1:
					note("Drive the mower over this marker, then east!")
				3:
					s.delivery = true
					note("Take frozen peas to Flo, near Lot 10.")
				_:
					reward(i + 5)
		"Help":
			resolve_encounter(true)


func talk(i):
	if i >= 10:
		return note("Tourist: Is this the line for the beach?")
	var person = Resident.PEOPLE[i]
	var key = person[0]
	var line = Resident.LINES[i][phase()] if s.memory.has(key) else person[2]
	if s.memory.get(key) == "dust-up":
		line += " And no rematch."
	if !s.memory.has(key):
		s.friends[key] = 1 + s.respect / 5
		s.memory[key] = "first hello"
	s.skills[3] += 1
	s.skills[2] += 1
	note(key + " • " + person[1] + " — " + line)
	if i == 0 and s.step in [1, 10]:
		advance()
		if s.step == 2:
			note("Buck: I won Florida Man of the Year. You? Start with my lawn.")
	if i == 9 and s.delivery:
		s.delivery = false
		reward(8)


func equip(item):
	if s.hand != "":
		add_item(s.hand)
	s.hand = item
	s.uses = ITEMS[item][1]


func add_item(item):
	s.bag[item] = s.bag.get(item, 0) + 1


func price(item):
	return max(1, GOODS[item] - s.respect / 4)


func buy(item):
	var cost = price(item)
	if s.cash < cost or item in s.owned or (item == "Awning" and s.home):
		return
	s.cash -= cost
	match item:
		"Pickup":
			s.owned.append(item)
		"Awning":
			s.home = true
		_:
			add_item(item)


func use(item, sell = false):
	if !s.bag.get(item, 0):
		return
	if sell:
		s.cash += 2
	elif item in ITEMS:
		equip(item)
	elif item == "Chips":
		s.hp = min(100, s.hp + 30)
	elif item == "Soda":
		s.energy = min(100, s.energy + 45)
	else:
		var slot = int(item == "Shirt")
		if s.gear[slot] != "":
			add_item(s.gear[slot])
		s.gear[slot] = item
		if slot:
			s.look[2] = 2
	s.bag[item] -= 1
	if !s.bag[item]:
		s.bag.erase(item)


func exit_car():
	car = -1
	dash = 0
	p = slide(p, Vector2(0, 15))


func hurt(amount):
	if dodge > 0:
		return
	s.hp -= amount
	flash = .25
	if s.hp <= 0:
		car = -1
		s.room = -1
		p = park.doors[14] + Vector2(0, 15)
		s.hp = 100
		s.stars = 0
		note("Hospital discharge. Even your lint survived.")


func crime():
	s.stars = min(MAX_ACTIVE_STARS, s.stars + 1)
	heat = [0, 12, 15, 19][s.stars]
	if s.stars == 3:
		publish("three_stars", "%s Earns Three Stars From Sheriff, Zero From Travel Guide" % s.name)
	dispatch()


func dispatch():
	if crowd[2].pos.distance_to(p) > 175:
		crowd[2].pos = backup_point(1)
	if s.stars >= 2 and crowd.size() == 15:
		for i in [-1, 1]:
			crowd.append(Resident.new(21 + i, backup_point(i)))
	if s.stars == 3 and crowd.size() == 17:
		crowd.append(Resident.new(22, backup_point(1) + Vector2(0, 5)))
		var lane = [190, 360, 530].reduce(
			func(a, b): return a if absf(a - p.y) < absf(b - p.y) else b
		)
		var barrier_x = clampf(p.x + (115 if p.x < 390 else -115), 80, 700)
		roadblock = Rect2(barrier_x, lane - 12, 8, 24)


func backup_point(side):
	for n in 12:
		var point = p + Vector2(115 * side, 0).rotated(n * PI / 6)
		if park.clear(point, 6):
			return point
	return crowd[2].home


func arrest():
	s.stars = 0
	s.record += 1
	car = -1
	s.room = 13
	s.jailed = true
	p = Vector2(200, 95)
	note("Booked! Walk to the red mat for release.")


func strike(kind):
	if car >= 0 or s.room >= 0 or attack > 0 or s.energy < 8 or dodge > 0:
		return
	if kind == "Throw" and (s.hand == "" or !shot.is_empty()):
		return
	attack_kind = kind
	attack = .32
	s.energy -= 8
	s.skills[0] += 1
	if kind == "Throw":
		s.skills[5] += 1
	var item = s.hand if kind != "Kick" else ""
	var spec = ITEMS.get(item, [15 if kind == "Kick" else 10, 1, 80])
	if kind == "Throw":
		shot = {"point": p, "dir": face, "life": .65, "spec": spec, "item": item}
		s.hand = ""
	else:
		if item != "":
			s.uses -= 1
			if s.uses <= 0:
				s.hand = ""
		impact(p + face * 10, spec, item, kind)


func impact(point, spec, item, kind):
	var hit = false
	if s.step == 5 and point.distance_to(Chapter.POINTS[5]) < 31 and item != "":
		advance()
		hit = true
	if s.step == 6 and kind == "Kick" and point.distance_to(Chapter.POINTS[6]) < 31:
		advance()
		crime()
		crowd[2].pos = Vector2(180, 355)
		hit = true
	var story_duel = s.step == 9 and point.distance_to(crowd[0].pos) <= 21
	if event >= 0 and point.distance_to(event_pos) < 19 and !hit and !story_duel:
		resolve_encounter(false)
		show_impact(point, kind)
		return true
	if !hit and !story_duel:
		for i in range(7, SPOTS.size()):
			if i not in s.removed and i not in s.broken_props and point.distance_to(SPOTS[i]) < 12:
				s.broken_props.append(i)
				publish(
					"broken_%d" % i, "%s Breaks %s, Calls It Modern Art" % [s.name, ITEMS.keys()[i]]
				)
				hit = true
				break
	var candidates = crowd.duplicate()
	candidates.sort_custom(
		func(a, b): return a.pos.distance_squared_to(point) < b.pos.distance_squared_to(point)
	)
	for npc in candidates:
		if story_duel and npc.id != 0:
			continue
		if (
			npc.mode == Resident.Mode.DOWN
			or npc.pos.distance_to(point) > (17 if kind == "Throw" else 21)
		):
			continue
		if !park.clear((npc.pos + point) * .5, 1):
			continue
		if kind != "Throw" and (npc.pos - p).dot(face) < -3:
			continue
		if hit and !((s.step == 9 or s.step == 10) and npc.id == 0):
			break
		var duel = npc.id == 0 and s.step == 9
		if duel:
			advance()
		if !duel:
			npc.hp -= spec[0] + s.skills[0] / 10
		var direction = shot.get("dir", face) if kind == "Throw" else face
		npc.velocity = direction * spec[2]
		if npc.id < 10:
			var key = Resident.PEOPLE[npc.id][0]
			s.memory[key] = "dust-up"
			s.friends[key] = s.friends.get(key, 0) - 2
		for other in crowd:
			if other.pos.distance_to(point) < 95:
				other.scare()
		if !duel:
			# The victim or any conscious bystander reports the disturbance.
			if crowd.any(
				func(w): return w.mode != Resident.Mode.DOWN and w.pos.distance_to(point) < 95
			):
				crime()
		if npc.hp <= 0:
			npc.mode = Resident.Mode.DOWN
			npc.timer = 5
			s.xp += 5
		hit = true
		break
	if hit:
		show_impact(point, kind)
	return hit


func show_impact(point, kind):
	impact_at = point
	freeze = .085
	art.queue_redraw()
	if sound:
		audio.stream = hit_sounds[kind]
		audio.play()


func drive_checks(dt):
	s.cars[car] = [p.x, p.y]
	if car != 0:
		return
	if s.step == 3:
		for i in 3:
			if i not in s.grass and p.distance_to(Chapter.GRASS[i]) < 21:
				s.grass.append(i)
				s.cash += 3
				if s.grass.size() == 3:
					advance()
	if 6 not in s.issues:
		if p.distance_to(SIDES[1]) < 20:
			dash = 7
		elif dash > 0 and p.distance_to(Vector2(638, 360)) < 24:
			reward(6)


func _physics_process(dt):
	if ui.page != "play":
		return
	if freeze > 0:
		freeze -= dt
		return
	clock += dt
	s.world_time = fposmod(s.world_time + dt, DAY_LENGTH)
	notice -= dt
	dodge -= dt
	attack -= dt
	flash -= dt
	dash -= dt
	var axis = ui.axis()
	moving = axis.length() > 0
	sprint = moving and ui.held("Run") and s.energy > 1
	if moving and dodge <= 0:
		face = axis.normalized()
	if car >= 0:
		engine.drive(self, axis, dt)
		if car >= 0:
			drive_checks(dt)
	else:
		if sprint:
			s.energy -= dt * 14
			s.skills[1] += dt
		elif attack <= 0 and dodge <= 0:
			s.energy = min(100, s.energy + dt * 14)
		var speed = (96 if sprint else 56) + int("Boots" in s.gear) * 12
		p = slide(p, (face * 182 if dodge > 0 else axis * speed) * dt)
	if s.room < 0:
		outdoors(dt)
	else:
		engine.speed = 0
	var lead = engine.facing * minf(28, engine.speed * .18) if car >= 0 else axis * 13
	camera = camera.lerp(p + lead, 1 - exp(-9 * dt))
	update_view()


func outdoors(dt):
	if !shot.is_empty():
		var distance = dt * 210
		var segments = maxi(1, ceili(distance / 5))
		for segment in segments:
			shot.point += shot.dir * distance / segments
			if !park.clear(shot.point, 1) or impact(shot.point, shot.spec, shot.item, "Throw"):
				shot = {}
				break
		if !shot.is_empty():
			shot.life -= dt
			if shot.life <= 0:
				shot = {}
	if !s.stars:
		roadblock = Rect2()
		if crowd.size() > 15:
			crowd.resize(15)
	for npc in crowd:
		npc.tick(self, dt)
		if s.room >= 0:
			return
	if s.stars:
		var spotted = crowd.any(
			func(npc):
				return (
					(npc.id == 2 or npc.id >= 20)
					and npc.mode != Resident.Mode.DOWN
					and npc.pos.distance_to(p) < 45
				)
		)
		if !spotted:
			heat -= dt
		if heat <= 0:
			if s.stars == 3:
				publish("escape", "%s Evades Roadblock, Blames Unusually Fast Flip-Flops" % s.name)
			s.stars = 0
	if s.step == 7 and !s.stars:
		advance()

	if s.step == 4:
		if s.hand != "":
			advance()
		elif 0 in s.removed:
			s.removed.erase(0)
	if (
		6 in s.removed
		and 9 not in s.issues
		and s.hand != "Trolley"
		and !s.bag.has("Trolley")
		and shot.is_empty()
	):
		s.removed.erase(6)
	if s.step == 5:
		bite -= dt
		if p.distance_to(Chapter.POINTS[5]) < 17 and bite <= 0:
			hurt(7)
			bite = 1.5
			note("The gator changes the channel with its teeth!")
	if s.step == 5 and s.hand == "" and shot.is_empty():
		if p.distance_to(Chapter.POINTS[5]) < 35:
			equip("Noodle")
			note("A pool noodle floats ashore.")
	if s.step == 8 and s.infamy >= 20:
		race -= dt
		if race <= 0 and flags:
			flags = 0
			note("Buck wins this heat! Return to the first flag.")
		if flags:
			crowd[0].pos = Chapter.FLAGS[0].lerp(Chapter.FLAGS[2], clamp(1 - race / 15, 0, 1))
			crowd[0].walking = true
		if p.distance_to(target()) < 20:
			if !flags:
				race = 15
				note("Buck: Last one across buys the swamp!")
			flags += 1
			if flags == 3:
				flags = 0
				advance()
				note("Buck demands a rematch. One clean hit wins!")
	if s.hand == "Trolley" and p.distance_to(park.doors[12]) < 30:
		s.hand = ""
		reward(9)
	event_time -= dt
	if event_time <= 0:
		event = encounters.next()
		event_time = 32
		var incident = EVENTS[event]
		event_pos = Vector2(
			clampf(p.x - 85, 40, 570) if incident[4] else clampf(p.x + 70, 60, 700), incident[3]
		)
		note(incident[0] + " nearby. Find the orange marker!")
	if event >= 0:
		event_pos.x += dt * EVENTS[event][4]
		if event_pos.x > 750:
			event = -1
