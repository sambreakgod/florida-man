extends RefCounted
const PEOPLE = [
	["Buck", "Reigning champ", "My trophy has its own parking space."],
	["Dot", "Manager", "Rent's due whenever the sinkhole stops."],
	["Sal", "Sheriff", "Keep the peace. It's my lunch break."],
	["Bea", "Shopkeeper", "Our milk expires yesterday. Local tradition."],
	["Ray", "Conspiracy buff", "The flamingos are recording us."],
	["Tina", "Retired wrestler", "My knees still get a standing ovation."],
	["Gus", "Angler", "Caught a bass wearing my watch."],
	["Kit", "Mechanic", "Replaced your spark plug with optimism."],
	["Earl", "Angry neighbour", "That's MY public sidewalk!"],
	["Flo", "Local eccentric", "My mail is delivered by thunderstorm."]
]
enum Mode { IDLE, WALK, RUN, DEFEND, DOWN, PURSUE }
var id: int
var pos: Vector2
var home: Vector2
var mode = Mode.IDLE
var timer = 0.0
var cooldown = 0.0
var hp = 35
var velocity = Vector2.ZERO
var heading = Vector2.RIGHT
var walking = false


func _init(index, point):
	id = index
	pos = point
	home = point


func scare():
	if mode == Mode.DOWN or id >= 20:
		return
	mode = Mode.DEFEND if id in [2, 5, 8, 12] else Mode.RUN
	timer = 3


# Morning, afternoon and evening destinations and conversation.
const ROUTINES = [
	[[172, 146], [480, 190], [320, 528]],
	[[140, 145], [370, 360], [110, 146]],
	[[290, 650], [550, 360], [370, 530]],
	[[110, 654], [141, 660], [196, 530]],
	[[220, 190], [497, 535], [420, 657]],
	[[330, 532], [450, 526], [620, 360]],
	[[483, 620], [531, 584], [510, 656]],
	[[470, 213], [205, 162], [365, 529]],
	[[130, 335], [99, 353], [144, 309]],
	[[145, 645], [535, 530], [192, 650]]
]
const LINES = [
	[
		"Mornings are for trophy wax.",
		"I'm training my winning hand. It's the waving one.",
		"That was a warm-up. Tomorrow's also a warm-up."
	],
	[
		"Trash pickup is a concept, not a date.",
		"Lot inspections. Pretend your porch is legal.",
		"I count trailers until one stops moving."
	],
	[
		"Breakfast is a legal gray area.",
		"Stop signs are not a suggestion box.",
		"If it's glowing, quit poking it."
	],
	[
		"Fresh coffee. The mug is older.",
		"Buy two sodas and I can retire one minute early.",
		"The freezer is making an outside noise."
	],
	[
		"Dawn is when they change the flamingo batteries.",
		"Every antenna points at my casserole.",
		"Don't look at the moon. It charges by the stare."
	],
	[
		"I bench-press yesterday's regrets.",
		"That's a folding chair, not a finisher.",
		"I only fight the thermostat after eight."
	],
	[
		"Fish bite at dawn. Mosquitoes work doubles.",
		"Water's quiet. That's how it gets you.",
		"I threw back the watch; it was running slow."
	],
	[
		"Spark plugs and coffee. Same invoice.",
		"That rattle is the optional percussion package.",
		"If it still runs, the bolts were decorative."
	],
	[
		"I can hear your grass growing.",
		"Your shadow crossed my property line.",
		"I'm off duty from complaining. Starting tomorrow."
	],
	[
		"I put shoes on my wind chimes.",
		"I'm hosting a séance for the remote.",
		"Tell the porch light I said good night."
	]
]
const LOOKS = [
	[0, 1, 0, 1],
	[2, 3, 4, 2],
	[1, 0, 1, 3],
	[2, 2, 3, 1],
	[1, 3, 2, 0],
	[0, 4, 4, 3],
	[0, 3, 3, 2],
	[1, 2, 1, 0],
	[0, 0, 2, 2],
	[2, 4, 0, 3]
]
var path = PackedVector2Array()
var repath = 0.0
var goal = Vector2.INF


func tick(game, dt):
	timer -= dt
	cooldown -= dt
	repath -= dt
	walking = false
	if mode == Mode.DOWN:
		if timer <= 0:
			hp = 35
			pos = home
			mode = Mode.IDLE
		return
	if velocity.length() > 2:
		var next = game.slide(pos, velocity * dt)
		velocity = velocity.move_toward(Vector2.ZERO, 450 * dt) if next != pos else Vector2.ZERO
		pos = next
		return
	var gap = game.p - pos
	var destination = home
	var speed = 22.0
	var officer = game.s.stars > 0 and (id == 2 or id >= 20)
	if officer:
		mode = Mode.PURSUE
		speed = 68 if id != 22 else 94
		destination = game.p
	elif mode in [Mode.RUN, Mode.DEFEND] and timer > 0:
		speed = 48
		destination = game.p if mode == Mode.DEFEND else pos - gap.normalized() * 65
	else:
		mode = Mode.WALK
		if id < 10:
			var coords = ROUTINES[id][game.phase()]
			destination = Vector2(coords[0], coords[1])
		else:
			destination += Vector2(24 * sin(game.clock / 10 + id), 0)
		if id == 0 and game.s.step in [0, 1, 9, 10]:
			destination = home
		# Residents give an infamous player space. Respected players can approach.
		if id not in [0, 2, 9] and id < 10 and game.s.infamy >= 24:
			var comfort = 23 if game.s.respect >= 12 else 43
			if gap.length() < comfort:
				destination = pos - gap.normalized() * 35
				speed = 18
		if destination == home and gap.length() < 27 and id == 0:
			return
		if gap.length() < 27 and speed == 22:
			return
	if gap.length() < 17 and cooldown <= 0:
		if officer and game.dodge <= 0:
			if id == 22:
				game.hurt(9)
				game.s.energy = maxf(0, game.s.energy - 22)
			else:
				game.arrest()
			cooldown = 1
			return
		if mode == Mode.DEFEND:
			game.hurt(12)
			cooldown = 1
			return
	if pos.distance_to(destination) < 4:
		return
	if repath <= 0 or goal.distance_to(destination) > 32:
		path = game.park.route(pos, destination)
		repath = .45 + (id % 5) * .04
		goal = destination
	while !path.is_empty() and pos.distance_to(path[0]) < 3:
		path.remove_at(0)
	var anchor = destination if path.is_empty() else path[0]
	heading = (anchor - pos).normalized()
	var next = game.slide(pos, (anchor - pos).limit_length(dt * speed), 5, officer)
	walking = next != pos
	pos = next
