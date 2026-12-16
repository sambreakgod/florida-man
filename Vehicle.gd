extends RefCounted
const TYPES = [["Mower", 92, 105, 5, 65], ["Pickup", 162, 78, 3, 140],
	["Golf cart", 118, 130, 6, 85], ["Utility buggy", 146, 118, 4.5, 110]
]
var speed = 0.0
var facing = Vector2.RIGHT


func drive(game, axis, dt):
	var spec = TYPES[game.car]
	var handling = 1.0 + (game.rank(2) - 1) * .035
	var throttle = axis.length()
	var steering_error = 0.0
	if throttle > .05:
		steering_error = absf(angle_difference(facing.angle(), axis.angle()))
		var turn_rate = spec[3] * lerpf(1.55, .9, speed / spec[1])
		facing = Vector2.from_angle(rotate_toward(facing.angle(), axis.angle(), dt * turn_rate * handling))
	# Brake for sharp turns instead of continuing straight at full throttle.
	var target_speed = throttle * spec[1] * lerpf(1, .18, steering_error / PI)
	speed = move_toward(speed, target_speed, dt * spec[2] * handling * (3 if target_speed < speed else 1))
	var movement = facing * speed * dt
	var next = game.slide(game.p, movement, 14)
	var obstruction = (next - game.p).distance_to(movement)
	game.p = next
	if obstruction > movement.length() * .65 and speed > 16:
		if speed > 46:
			game.s.condition[game.car] = maxi(0, game.s.condition[game.car] - 5)
			game.note("Crunch! Vehicle -5")
		speed = 0
		if !game.s.condition[game.car]:
			game.s.cars[game.car] = [next.x, next.y]
			game.exit_car()
