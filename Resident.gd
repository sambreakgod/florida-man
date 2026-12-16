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


func tick(game, dt):
	timer -= dt
	cooldown -= dt
	walking = false
	if mode == Mode.DOWN:
		if timer <= 0:
			hp = 35
			pos = home
			mode = Mode.IDLE
		return
	var gap = game.p - pos
	if velocity.length() > 2:
		pos = game.slide(pos, velocity * dt)
		velocity = velocity.move_toward(Vector2.ZERO, 600 * dt)
		return
	if id >= 20 or (id == 2 and game.s.stars):
		mode = Mode.PURSUE
	elif mode == Mode.PURSUE:
		mode = Mode.IDLE
		timer = 0
	if timer <= 0 and mode != Mode.PURSUE:
		timer = randf_range(1, 3)
		mode = Mode.WALK if randf() < 0.65 else Mode.IDLE
		var target = home + Vector2(36 * sin(game.clock / 24 + id), 0)
		heading = (
			(target - pos).normalized()
			if pos.distance_to(target) > 28
			else Vector2.RIGHT.rotated(randf() * TAU)
		)
	var speed = 13
	if mode in [Mode.DEFEND, Mode.RUN, Mode.PURSUE]:
		speed = 68 if mode == Mode.PURSUE else 46
		heading = gap.normalized() * (-1 if mode == Mode.RUN else 1)
		if gap.length() < 17 and mode != Mode.RUN and cooldown <= 0:
			cooldown = 1
			if mode == Mode.PURSUE:
				game.arrest()
			else:
				game.hurt(12)
			return
	elif mode == Mode.IDLE or gap.length() < 25:
		return
	walking = true
	pos = game.slide(pos, heading * dt * speed)
