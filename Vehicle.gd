extends RefCounted
const TYPES = [["Mower", 92, 105, 5, 65], ["Pickup", 162, 78, 3, 140]]
var speed = 0.0
var facing = Vector2.RIGHT


func drive(game, axis, dt):
	var spec = TYPES[game.car]
	speed = move_toward(
		speed, axis.length() * spec[1], dt * spec[2] * (3 if axis == Vector2.ZERO else 1)
	)
	if axis.length() > 0:
		facing = Vector2.from_angle(rotate_toward(facing.angle(), axis.angle(), dt * spec[3]))
	var next = game.slide(game.p, facing * speed * dt, 14)
	if next == game.p and speed > 30:
		game.s.condition[game.car] = max(0, game.s.condition[game.car] - 5)
		speed = 0
		game.note("Crunch! Vehicle -5")
		if !game.s.condition[game.car]:
			game.exit_car()
	game.p = next
