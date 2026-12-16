extends RefCounted
const Legend = preload("res://Legend.gd")
const TITLES = [
	"Welcome to Florida",
	"Mow Money, Mow Problems",
	"See You Later, Alligator",
	"Lawn and Order",
	"The Trailer Park Champion",
	"Champion • Free roam"
]
const TASKS = [
	"Enter HOME",
	"Meet Buck outside",
	"Fix & board the mower",
	"Cut three gold tufts",
	"Grab a prop near the swamp",
	"Bonk the gator for the remote",
	"Kick Earl’s fence by lot 6",
	"Lose the law or serve time",
	"Beat Buck’s three flags in 15s",
	"Land a hit on Buck",
	"Talk to Buck for the crown",
	"Explore or find blue errands"
]
const ISSUES = [
	"Man Moves In, Property Values Move Out",
	"Man Invents Drive-Through Gardening",
	"Local Gator Loses Control of Television",
	"Fence Presses Charges",
	"Trailer Park Elects Its Own Natural Disaster",
	"Raccoon Returns Wallet, Keeps Coupons",
	"Speed Limit Lowered to One Mower",
	"Gnome Found Three Counties from Pants",
	"Frozen Peas Arrive Mildly Warm",
	"Shopping Cart Rejoins Herd"
]
const SIDE = [
	"Catch wallet raccoon",
	"Mower dash • east to flag in 7s",
	"Find the garden gnome",
	"Deliver peas to Flo",
	"Return trolley to MART"
]
const GRASS = [Vector2(280, 148), Vector2(340, 148), Vector2(405, 148)]
const FLAGS = [Vector2(230, 190), Vector2(415, 190), Vector2(570, 190)]
const POINTS = [
	Vector2(110, 120),
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2(521, 602),
	Vector2(534, 604),
	Vector2(95, 330),
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO,
	Vector2.ZERO
]


static func fresh():
	var state = {
		"look": [0, 0, 0, 0],
		"name": "Sunny",
		"cash": 50,
		"hp": 100,
		"energy": 100.0,
		"xp": 0,
		"respect": 0,
		"infamy": 0,
		"record": 0,
		"stars": 0,
		"step": 0,
		"issues": [],
		"bag": {"Soda": 1, "Chips": 1},
		"gear": ["", ""],
		"skills": [0, 0, 0, 0, 0, 0],
		"friends": {},
		"memory": {},
		"owned": ["Broken mower"],
		"condition": [65, 140],
		"cars": [[215, 148], [470, 210]],
		"location": [110, 146],
		"room": -1,
		"grass": [],
		"hand": "",
		"uses": 0,
		"removed": [],
		"delivery": false,
		"home": false,
		"world_time": 105.0,
		"headlines": {},
		"broken_props": []
	}
	state.merge(Legend.defaults())
	Legend.migrate(state)
	return state


static func chapter(step):
	return [0, 0, 1, 1, 2, 2, 3, 3, 4, 4, 4, 5][step]


static func save_game(state, path):
	var f = FileAccess.open(path, FileAccess.WRITE)
	if !f:
		return false
	f.store_var(state)
	f.close()
	return true


static func read_game(path):
	var f = FileAccess.open(path, FileAccess.READ)
	return f.get_var() if f else null
