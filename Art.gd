extends Node2D

# Presentation only. The park, room, people and vehicles still live in the
# simulation's XY plane. The camera never rotates with the player.
const Part = preload("res://miniature/Part.gd")
const Scenery = preload("res://miniature/Scenery.gd")
const Objects = preload("res://miniature/Objects.gd")
const People = preload("res://miniature/People.gd")
const PAINT = preload("res://miniature/Paint.gdshader")
const GOLD = "ffdc55"
const MINT = "81fff2"
const LILAC = "f4bcff"
const WIDTH = 310.0
const PITCH = 49.0
var g
var camera = Camera3D.new()
var paint = ShaderMaterial.new()
var ground_paint = ShaderMaterial.new()
var active_parts = {}
var outdoors = Node3D.new()
var stage = Node3D.new()
var buildings = []
var palms = []
var actors = {}
var props = {}
var meshes = {}
var room_model: MeshInstance3D
var room_key = []
var wardrobe = []
var parked_yaw = {}
var awning: MeshInstance3D
var shade_material = StandardMaterial3D.new()
var labels = []
var focus: Vector2
var preview = false


func world(at: Vector2, height = 0.0) -> Vector3:
	return Vector3(at.x, height, at.y)


func project(at: Vector2, height = 0.0) -> Vector2:
	return camera.unproject_position(world(at, height))


func aim(screen: Vector2) -> Vector2:
	var ray = camera.project_ray_normal(screen)
	var origin = camera.project_ray_origin(screen)
	var point = origin - ray * (origin.y / ray.y)
	return (Vector2(point.x, point.z) - g.p).normalized()


func place(parent, mesh, at):
	var obj = Part.new()
	obj.mesh = mesh
	obj.position = world(at)
	obj.material_override = paint
	parent.add_child(obj)
	return obj


func shadow(parent, at, width, depth):
	var mesh = PlaneMesh.new()
	mesh.size = Vector2(width, depth)
	var obj = place(parent, mesh, at)
	obj.position.y = .97
	obj.material_override = shade_material
	return obj


func _ready():
	paint.shader = PAINT
	var gradient = GradientTexture2D.new()
	gradient.fill = GradientTexture2D.FILL_RADIAL
	gradient.fill_from = Vector2(.5, .5)
	gradient.fill_to = Vector2(1, .5)
	gradient.gradient = Gradient.new()
	gradient.gradient.offsets = PackedFloat32Array([0, .48, 1])
	gradient.gradient.colors = PackedColorArray([Color("271f45a1"), Color("29244472"), Color("31245000")])
	shade_material.albedo_texture = gradient
	shade_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	shade_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	add_child(camera)
	add_child(outdoors)
	add_child(stage)
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect = Camera3D.KEEP_WIDTH
	camera.far = 1500
	camera.environment = Environment.new()
	camera.environment.background_mode = Environment.BG_COLOR
	camera.environment.background_color = Color("211f38")
	var ground = Scenery.new()
	ground.terrain(g.park)
	ground_paint.shader = preload("res://miniature/Ground.gdshader")
	place(outdoors, ground.mesh(), Vector2.ZERO).material_override = ground_paint
	var fence = Scenery.new()
	fence.fence()
	var panels = fence.mesh()
	for x in [50, 590]:
		place(outdoors, panels, Vector2(x, 320))
	var pool = Scenery.new()
	pool.poolside()
	place(outdoors, pool.mesh(), Vector2.ZERO)
	for i in g.park.doors.size():
		var at = g.park.doors[i]
		var key = i % 6 if i < 12 else i
		if !meshes.has(key):
			var lot = Scenery.new()
			lot.trailer(key)
			meshes[key] = lot.mesh()
		buildings.append(place(outdoors, meshes[key], at))
		shadow(outdoors, at + Vector2(5, -22), 148, 90)
		for side in [-1, 1]:
			shadow(outdoors, at + Vector2(36 * side, -3), 56, 27)
	var roof = Scenery.new()
	roof.block(0, 31, 2, 53, 3, 17, "ffc438", 1, Basis(Vector3.RIGHT, .21))
	awning = place(outdoors, roof.mesh(), g.park.doors[0])
	var tree = Scenery.new()
	tree.palm()
	var foliage = tree.mesh()
	for at in g.park.palms:
		var palm = place(outdoors, foliage, at)
		palm.rotation.y = at.y * .17
		palms.append(palm)
		shadow(outdoors, at + Vector2(8, -4), 52, 39)


func set_camera(center: Vector2, width: float, pitch: float, elevation: float):
	focus = center
	camera.size = width
	camera.rotation_degrees.x = -pitch
	camera.position = world(center, elevation) + camera.basis.z * 490


func near_view(at: Vector2):
	var delta = (at - focus).abs()
	return delta.x < 205 and delta.y < 188


func label(at, title, height, color = "fff6da"):
	if near_view(at):
		labels.append([project(at, height), title, color])


func person(id, at, direction, walking, running, action = 0.0, kind = "", dodge = 0.0, fall = -1.0, recoil = 0.0):
	if id != -1 and !near_view(at):
		return
	if !actors.has(id):
		var look = g.s.look
		if id >= 0:
			look = g.Resident.LOOKS[id] if id < 10 else [id % 3, id % 5, (id + 2) % 5, id % 4]
		var actor = People.new()
		stage.add_child(actor)
		actor.build(paint, look, id, g.s.gear if id < 0 else [])
		actors[id] = [actor, shadow(stage, at, 28, 18)]
	var body = actors[id][0]
	active_parts[body] = true
	body.show()
	body.position = world(at)
	body.pose(g.clock, direction, walking, running, action, kind, dodge, fall, recoil)
	body.position.y += .65
	var shade = actors[id][1]
	shade.show()
	shade.position = world(at + Vector2(2, -1), .98)


func object_mesh(item):
	if !meshes.has(item):
		var model = Objects.new()
		if item in ["Gator", "Raccoon", "K9"]:
			model.animal(item)
		elif item in ["Mower", "Pickup", "Golf cart", "Utility buggy"]:
			model.vehicle(["Mower", "Pickup", "Golf cart", "Utility buggy"].find(item))
		else:
			model.prop(item)
		meshes[item] = model.mesh()
	return meshes[item]


func show_object(slot, item, at, height = .7, yaw = 0.0, roll = 0.0, bias = Vector3.ZERO):
	if bias == Vector3.ZERO and !near_view(at):
		return
	var mesh = object_mesh(item)
	if !props.has(slot):
		props[slot] = [place(stage, mesh, at), shadow(stage, at, 22, 16)]
	var obj = props[slot][0]
	active_parts[obj] = true
	if obj.mesh != mesh:
		obj.mesh = mesh
	obj.position = world(at, height) + bias
	obj.rotation = Vector3(0, yaw, roll)
	obj.show()
	var shade = props[slot][1]
	shade.position = world(at + Vector2(2, -1), .96)
	shade.rotation.y = yaw
	var size = mesh.get_aabb().size
	shade.scale = Vector3(maxf(1, size.x / 14), 1, maxf(1, size.z / 11))
	shade.show()


func sync(light):
	labels.clear()
	active_parts.clear()
	preview = g.ui.page in ["title", "create"]
	var outside = !preview and g.s.room < 0
	outdoors.visible = outside or g.ui.page == "title"
	if room_model and (preview or outside):
		room_model.hide()
	if wardrobe != [g.s.look, g.s.gear]:
		wardrobe = [g.s.look.duplicate(), g.s.gear.duplicate()]
		if actors.has(-1):
			for part in actors[-1]:
				part.queue_free()
			actors.erase(-1)
	var tint = Vector3(.53, .63, .87).lerp(Vector3.ONE, light) if outside else Vector3.ONE
	paint.set_shader_parameter("daylight", tint)
	ground_paint.set_shader_parameter("daylight", tint)
	if preview:
		show_preview()
	elif outside:
		set_camera(g.camera, WIDTH, PITCH, 12)
		show_park()
	else:
		set_camera(Vector2(200, 130), WIDTH, PITCH, 10)
		show_room()
	if !preview and g.car < 0:
		person(-1, g.p, g.face, g.moving, g.sprint, g.attack, g.attack_kind, g.dodge,
			-1, maxf(g.flash * 4, 0))
		# On foot, bias the miniature towards the orthographic camera so a
		# parked vehicle or passing resident can't obscure the controls' focus.
		var bias = camera.basis.z * 48
		actors[-1][0].position += bias
		if g.s.hand != "":
			var swing = sin(PI * clampf(g.attack / .32, 0, 1))
			var hand = g.p + g.face * (10 + swing * 7) + g.face.orthogonal() * 5
			show_object("hand", g.s.hand, hand, 8 + swing * 3, 0, -swing * 1.7, bias)
	for pair in actors.values() + props.values():
		if !active_parts.has(pair[0]):
			pair[0].hide()
			pair[1].hide()
	queue_redraw()


func show_preview():
	if g.ui.page == "title":
		set_camera(Vector2(126, 141), 112, 27, 16)
		for i in buildings.size():
			buildings[i].visible = i == 0
		awning.hide()
		person(-1, Vector2(98, 149), Vector2(.28, 1), false, false)
		show_object("cover", "Mower", Vector2(137, 144), .7, -.85)
		show_object("pink", "Flamingo", Vector2(76, 136))
	else:
		set_camera(Vector2(22, 0), 94, 21, 15)
		person(-1, Vector2.ZERO, Vector2(.16, 1), false, false)
	if actors.has(-1):
		actors[-1][0].head.rotation.x = -.18
		actors[-1][0].head.rotation.y = .08


func show_room():
	var key = [g.room.layout, g.room.installed]
	if key != room_key:
		room_key = key.duplicate(true)
		var model = Scenery.new()
		model.interior(g.room)
		if room_model:
			room_model.mesh = model.mesh()
		else:
			room_model = place(stage, model.mesh(), Vector2.ZERO)
	room_model.show()
	if g.s.room == 12:
		for i in 6:
			show_object(i, g.ITEMS.keys()[i], Vector2(130 + i * 28, 106))
	label(Vector2(200, 182), "RELEASE" if g.s.room == 13 else "EXIT", 2)


func show_park():
	for i in buildings.size():
		var door = g.park.doors[i]
		var delta = door - g.p
		# Cut away only the shell between the camera and a player behind it.
		buildings[i].visible = !(absf(delta.x) < 51 and delta.y >= 50 and delta.y < 91)
		if buildings[i].visible:
			label(door + Vector2(0, -24), g.park.SIGNS[i], 37)
	awning.visible = g.s.home and buildings[0].visible
	for i in palms.size():
		var offset = g.park.palms[i] - g.p
		palms[i].visible = !(absf(offset.x) < 32 and offset.y > -15 and offset.y < 72)
	for i in g.SPOTS.size():
		if i not in g.s.removed and i not in g.s.broken_props:
			show_object(i, g.ITEMS.keys()[i], g.SPOTS[i])
	if g.s.stars == 3 and g.roadblock.has_area():
		show_object("roadblock", "Barrier", g.roadblock.get_center())
	for i in g.Vehicle.TYPES.size():
		if i > 1 and g.Vehicle.TYPES[i][0] not in g.s.owned:
			continue
		var driving = i == g.car
		if !near_view(g.vehicle(i)):
			continue
		if driving:
			parked_yaw[i] = atan2(g.engine.facing.x, g.engine.facing.y)
		var yaw = parked_yaw.get(i, PI * .38 if i < 2 else .18)
		var bounce = absf(sin(g.clock * 16)) * g.engine.speed * .007 if driving else 0.0
		show_object(30 + i, g.Vehicle.TYPES[i][0], g.vehicle(i), .6 + bounce, yaw)
		if driving and i == 0:
			person(-1, g.p - g.engine.facing * 6, g.engine.facing, false, false)
			actors[-1][0].position.y += 9 + bounce
	for npc in g.crowd:
		if !near_view(npc.pos):
			continue
		var id = npc.id
		var down = npc.mode == g.Resident.Mode.DOWN
		if id == 22:
			show_object("dog", "K9", npc.pos, .7, atan2(npc.heading.x, npc.heading.y), 1.5 if down else 0)
		else:
			var defending = npc.mode == g.Resident.Mode.DEFEND
			var attack = maxf(0, npc.cooldown - .68) if defending else 0.0
			person(id, npc.pos, npc.heading, npc.walking, npc.mode in [g.Resident.Mode.RUN, g.Resident.Mode.PURSUE],
				attack, "Hit", 0, 5 - npc.timer if down else -1.0, minf(npc.velocity.length() / 90, 1))
		if !down and (id < 10 or id >= 20):
			var title = g.Resident.PEOPLE[id][0] if id < 10 else ("K9" if id == 22 else "LAW")
			label(npc.pos, title, 37 if id != 22 else 23)
	if !g.shot.is_empty():
		show_object("shot", g.shot.item, g.shot.point, 11 + 12 * sin(g.shot.life / .65 * PI), 0, g.shot.life * 14)
	show_tasks()


func show_tasks():
	for i in 4:
		if i + 5 in g.s.issues or (i == 3 and g.s.delivery):
			continue
		var at = g.side_pos(i)
		show_object(40 + i, ["Raccoon", "Flag", "Gnome", "Cooler"][i], at)
		label(at, ["Wallet", "START", "Gnome", "Peas"][i], 27, MINT)
	if 6 not in g.s.issues:
		label(Vector2(638, 360), "FINISH", 6, MINT)
	if g.s.step <= 5:
		show_object("swamp", "Gator", g.Chapter.POINTS[5])
	if g.s.step == 3:
		for i in 3:
			if i not in g.s.grass:
				show_object(50 + i, "Grass", g.Chapter.GRASS[i])
	if g.event >= 0:
		var at = g.event_pos
		label(at, g.EVENTS[g.event][0], 41, "ffad62")
		var items = {0: "Gator", 3: "Raccoon", 4: "Mower", 5: "Flamingo", 7: "Cooler",
			10: "Chair", 11: "Pan", 13: "Noodle", 14: "Traffic cone"}
		if items.has(g.event):
			show_object("incident", items[g.event], at)
			if g.event == 3:
				show_object("raid", "Bin", at - Vector2(11, 0))
		else:
			for i in 2:
				var punch = .16 if g.event == 1 and sin(g.clock * 6) * (2 * i - 1) > 0 else 0.0
				person(30 + i, at - Vector2(24 * i, 0), Vector2.LEFT if !i else Vector2.RIGHT, true, false, punch)
	if g.s.step < 4:
		return
	var hubs = {g.Legend.BOARD: "Job board", g.Legend.ARENA: "Rec court", g.Legend.POND: "Fishing dock",
		g.Legend.TRADE: "Second-hand", g.Legend.MOTORS: "Motors"}
	for hub in hubs:
		label(hub, hubs[hub], 12, LILAC)
	if g.legend.run.is_empty():
		return
	var run = g.legend.run
	var at = g.legend.point()
	match run.title:
		"Alligator relocation":
			show_object("escort", "Gator", run.gator)
		"Fishing":
			show_object("float", "Coconut", at + Vector2(36, 0), 2 + sin(g.clock * 5))
		"Arm wrestling", "Fighting tournament":
			person(32, at + Vector2(16, -8), Vector2.LEFT, false, false, .16 if g.legend.timing(g) else 0)
		_:
			var items = {"Lawn mowing": "Grass", "Rubbish collection": "Bin",
				"Handyman jobs": "Rubber mallet", "Food delivery": "Cooler", "Mower race": "Flag"}
			show_object("job", items.get(run.title, "Traffic cone"), at)
	label(at, run.title, 38, LILAC)


func ring(at, radius, color):
	var center = project(at, 1)
	draw_set_transform(center, 0, Vector2(1, sin(deg_to_rad(PITCH))))
	draw_arc(Vector2.ZERO, radius * 800 / WIDTH, 0, TAU, 32, Color(color), 2, true)
	draw_set_transform(Vector2.ZERO)


func draw_dizzy(npc):
	var center = project(npc.pos - npc.heading * 17, 21)
	for i in 3:
		var phase = g.clock * 5 + i * TAU / 3
		var at = center + Vector2(cos(phase) * 18, sin(phase) * 5)
		var star = PackedVector2Array()
		for j in 10:
			star.append(at + Vector2.UP.rotated(phase + j * PI / 5) * (6 if j % 2 else 2.8))
		draw_colored_polygon(star, Color(GOLD))


func _draw():
	if preview:
		return
	if g.s.room < 0:
		for npc in g.crowd:
			if npc.mode == g.Resident.Mode.DOWN and near_view(npc.pos):
				draw_dizzy(npc)
		if !g.legend.run.is_empty():
			ring(g.legend.point(), 17 + sin(g.clock * 6), LILAC)
		if g.dodge > 0:
			ring(g.p, 13, "ffffff")
	var font = ThemeDB.fallback_font
	for entry in labels:
		var at = entry[0].round()
		if !Rect2(-60, -10, 920, 480).has_point(at):
			continue
		var width = font.get_string_size(entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13).x
		var start = at - Vector2(roundf(width * .5), 0)
		draw_string_outline(font, start, entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, 5, Color("25213be6"))
		draw_string(font, start, entry[1], HORIZONTAL_ALIGNMENT_LEFT, -1, 13, Color(entry[2]))
	if g.s.room < 0 and g.target() != Vector2.ZERO:
		var elevation = 45 if g.s.step in [1, 9, 10] else 30
		var pt = project(g.target(), elevation + 2 * sin(g.clock * 5))
		draw_colored_polygon([pt + Vector2(-12, -13), pt + Vector2(12, -13), pt + Vector2(0, 4)], Color("50303b"))
		draw_colored_polygon([pt + Vector2(-9, -11), pt + Vector2(9, -11), pt], Color(GOLD))
	if g.freeze > 0:
		var hit = project(g.impact_at, 15)
		for ray in 10:
			var dir = Vector2.from_angle(ray * TAU / 10)
			draw_line(hit + dir * 13, hit + dir * (27 + ray % 2 * 9), Color(GOLD), 4, true)
		draw_string_outline(font, hit - Vector2(29, 5), "POW!", 0, -1, 20, 6, Color("532546"))
		draw_string(font, hit - Vector2(29, 5), "POW!", 0, -1, 20, Color("ffef8e"))
