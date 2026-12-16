extends RefCounted

const ATTRIBUTES = ["Strength", "Stamina", "Driving", "Charisma", "Toughness", "Luck"]
const EFFECTS = [
	"Melee damage and arm wrestling", "Sprint efficiency and recovery", "Steering and acceleration",
	"Shop discounts and job tips", "Damage resistance and tournament guard", "Rare fishing and salvage finds"
]
const BOARD = Vector2(116, 565)
const ARENA = Vector2(618, 533)
const POND = Vector2(526, 629)
const TRADE = Vector2(117, 618)
const MOTORS = Vector2(202, 576)
# Routes stay on clear ground within Palmetto Pines.
const LANES = [
	[Vector2(242, 190), Vector2(422, 190), Vector2(625, 190), Vector2(721, 190)],
	[Vector2(105, 360), Vector2(291, 360), Vector2(471, 360), Vector2(649, 360)],
	[Vector2(161, 530), Vector2(349, 530), Vector2(519, 530), Vector2(698, 530)],
	[Vector2(116, 655), Vector2(307, 655), Vector2(493, 655), Vector2(520, 677)]
]
const JOBS = {
	"Lawn mowing": ["Cut", 21, [0, 1], "Sprinkler check! The last lawn is across the park."],
	"Rubbish collection": ["Bag", 19, [2, 1], "A raccoon audited the bins. There is one more stop."],
	"Alligator relocation": ["Guide", 28, [2, 3], "The gator took a detour to inspect the HOA."],
	"Scrap metal collection": ["Salvage", 23, [1, 2], "A heap of bent lawn chairs just came in."],
	"Food delivery": ["Deliver", 24, [3, 1], "Somebody ordered a side of emergency coleslaw."],
	"Handyman jobs": ["Repair", 26, [0, 4], "A porch light failed its dramatic audition."],
}
const ACTIVITIES = ["Mower race", "Fishing", "Arm wrestling", "Junk collecting", "Fighting tournament"]
const GOODS = {
	"Sun hat": [28, "clothing", 7],
	"Work jacket": [38, "clothing", 10],
	"Deck shoes": [34, "clothing", 9],
	"Practice paddle": [35, "weapon", 9],
	"Rubber mallet": [46, "weapon", 12],
	"Key lime pie": [12, "food", 3],
	"Boiled peanuts": [9, "food", 2],
	"Golf cart": [120, "vehicle", 0],
	"Utility buggy": [185, "vehicle", 0],
	"Couch": [62, "furniture", 0],
	"Lockbox": [42, "furniture", 0],
	"Neon flamingo": [30, "furniture", 0],
	"Mini fridge": [78, "furniture", 0],
	"Floor rug": [24, "furniture", 0],
	"Rubbish bag": [0, "loot", 2],
	"Scrap metal": [0, "loot", 5],
	"Old hubcap": [0, "loot", 9],
	"Bluegill": [0, "loot", 4],
	"Golden bass": [0, "loot", 14],
}
const FURNITURE = {
	"Couch": "Rest recovers 35 HP",
	"Lockbox": "Adds 16 storage spaces",
	"Neon flamingo": "Lights the front wall",
	"Mini fridge": "One soda per park day when resting",
	"Floor rug": "Changes the floor pattern"
}
const HEADLINES = [
	"Local Mower Cuts Grass, Leaves Ego Intact",
	"Raccoon Denies Involvement in Bin Audit",
	"Gator Relocated With Forwarding Address",
	"Scrap Pile Declared Historic Before Removal",
	"Coleslaw Arrives Under Its Own Power",
	"Porch Light Works, Neighbors Demand Investigation",
	"Mower Wins Race Despite Having Cup Holder",
	"Bluegill Refuses Comment on Catch",
	"Elbow Stays on Table in Historic First",
	"Hubcap Reunited With Absolutely Nothing",
	"Trailer Park Crowns New Folding-Chair Champion",
	"Local Legend Thanked at Residents' Cookout",
	"Infamous Neighbor Awarded Unofficial Parking Spot",
	"Bookies Wrong About Golden Bass",
	"Trailer Couch Passes Sitting Inspection",
	"Used Hubcap Changes Hands, Keeps Dents",
	"Golf Cart Makes First Legal Left Turn",
	"Fridge Holds Soda, Community Holds Breath",
	"Residents Form Committee to Thank One Person",
	"Local Eyesore Granted Landmark Status"
]
const GROWTH_LIMIT = 24.0
const MAX_XP = 270.0
const SAVE_VERSION = 3
var run = {}
var motion_xp = [0.0, 0.0]



static func defaults():
	return {
		"legend_version": SAVE_VERSION, "attribute_xp": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0],
		"daily_xp": [0.0, 0.0, 0.0, 0.0, 0.0, 0.0], "park_day": 0,
		"work": {}, "cooldowns": {}, "furniture": [], "stored_furniture": [], "storage": {}, "fridge_day": -1
	}


static func migrate(state):
	if state.legend_version < SAVE_VERSION:
		# Former counters, ordered by what actually earned them in Update 0.2.
		for i in 6:
			var old_index = [0, 1, -1, 3, -1, 4][i]
			if old_index >= 0 and old_index < state.skills.size():
				state.attribute_xp[i] = clampf(float(state.skills[old_index]), 0, 60)
	state.legend_version = SAVE_VERSION
	while state.cars.size() < 4:
		var index = state.cars.size()
		state.cars.append([[150, 575], [185, 575]][index - 2])
	while state.condition.size() < 4:
		state.condition.append([85, 110][state.condition.size() - 2])


static func level(state, attribute):
	var result = 1
	while result < 10 and state.attribute_xp[attribute] >= threshold(result + 1):
		result += 1
	return result


static func threshold(rank):
	return 3 * (rank - 1) * (rank + 10) / 2


static func gain(state, attribute, amount):
	var earned = minf(amount, GROWTH_LIMIT - state.daily_xp[attribute])
	earned = clampf(earned, 0, MAX_XP - state.attribute_xp[attribute])
	state.daily_xp[attribute] += earned
	state.attribute_xp[attribute] += earned


func headline(game, index):
	game.publish("legend_%02d" % index, HEADLINES[index])


func clear_run():
	run = {}
	motion_xp = [0.0, 0.0]


func availability(game, title):
	if game.s.step < 4:
		return "Finish Buck's first mowing job to unlock."
	if !run.is_empty():
		return "Finish or abandon your current activity."
	if game.s.stars:
		return "Lose the law first."
	if game.s.cooldowns.get(title, 0.0) > 0:
		return "Available again in %ds." % ceili(game.s.cooldowns[title])
	if title == "Residents' cookout" and game.s.respect < 12:
		return "Requires 12 respect."
	if title == "The midnight interview" and game.s.infamy < 24:
		return "Requires 24 infamy."
	if title == "Fighting tournament" and game.s.respect < 5:
		return "Requires 5 respect."
	if title in ["Residents' cookout", "The midnight interview"] and game.s.work.has(title):
		return "Already covered by The Florida Times."
	return ""


func start(game, title):
	var reason = availability(game, title)
	if reason != "":
		game.note(reason)
		return false
	var count = int(game.s.work.get(title, 0))
	var tier = 1 + count % 3
	run = {"title": title, "tier": tier, "index": 0, "timer": 0.0, "points": [],
		"complication": false, "score": 0, "misses": 0, "age": 0.0}
	if title in JOBS:
		var lane_index = (JOBS.keys().find(title) + count) % LANES.size()
		if title == "Alligator relocation":
			lane_index = 3 if tier % 2 else 2
		var lane = LANES[lane_index]
		run.points = lane.slice(0, tier + 1)
		if count % 4 == 2:
			run.points.append(Vector2(370, 675))
			run.complication = true
			game.note(JOBS[title][3])
		run.timer = (36.0 if title == "Food delivery" else 48.0) + tier * 15
		if title == "Alligator relocation":
			run.points.reverse()
			run["gator"] = run.points[0] + Vector2(-16, 0)
		if title == "Handyman jobs":
			run["repair"] = 0.0
	elif title == "Mower race":
		run.points = LANES[count % 3].duplicate()
		run.timer = 10.5 - tier * 1.3
	elif title == "Junk collecting":
		run.points = LANES[(count + 2) % 4].slice(1, 4)
		run.timer = 65.0
	elif title in ["Fishing", "Arm wrestling", "Fighting tournament"]:
		run.points = [POND if title == "Fishing" else ARENA]
		run.timer = 40.0
		run["cue_offset"] = randf_range(.0, .7) if title == "Fishing" else 0.0
		run["guard"] = 40.0 + game.rank(4) * 4.0
	else:
		run.points = [Vector2(291, 360) if title == "Residents' cookout" else Vector2(420, 657)]
		run.timer = 65.0
	game.s.cooldowns[title] = 15.0
	return true


func point():
	return Vector2.ZERO if run.is_empty() else run.points[run.index]


func instructions(game):
	var title = run.title
	if title in JOBS:
		var prefix = {
			"Lawn mowing": "Drive the mower over grass",
			"Rubbish collection": "Bag rubbish on foot",
			"Alligator relocation": "Walk the gator past each marker",
			"Scrap metal collection": "Salvage parts on foot",
			"Food delivery": "Deliver each order on foot",
			"Handyman jobs": "Hold still at each repair marker"
		}[title]
		if title == "Handyman jobs" and run.repair > 0:
			prefix = "Repairing • %.1fs" % run.repair
		return "%s • %d/%d" % [prefix, run.index + 1, run.points.size()]
	if title == "Mower race":
		return "Cross the flags in order • %d/%d%s" % [
			run.index + 1, run.points.size(), " • clock starts at flag 1" if run.index == 0 else ""
		]
	if title == "Junk collecting":
		return "Search each pile on foot • %d/3" % (run.index + 1)
	if title in ["Fishing", "Arm wrestling", "Fighting tournament"]:
		if game.p.distance_to(point()) > 24 or game.car >= 0:
			return "Go to the marker on foot"
		var cue = timing(game)
		var action = {"Fishing": "Reel", "Arm wrestling": "Push", "Fighting tournament": "Hit"}
		if title == "Fighting tournament" and run.score % 2:
			action[title] = "Dodge"
		var guard = " • Guard %d" % ceili(run.guard) if title == "Fighting tournament" else ""
		return "%s • %s • %d/%d%s" % [action[title], "NOW" if cue else "Wait", run.score, rounds(), guard]
	return "Meet the reporter at the marker"


func rounds():
	if run.title == "Fishing":
		return 1
	if run.title == "Arm wrestling":
		return 3
	return 4 + run.tier


func timing(game):
	var attribute = {"Fishing": 5, "Arm wrestling": 0, "Fighting tournament": 4}[run.title]
	var beat = fposmod(run.age + run.cue_offset, 2.0)
	return beat >= 1.0 and beat <= 1.52 + .035 * game.rank(attribute) - .05 * run.tier


func tick(game, delta):
	for title in game.s.cooldowns.keys():
		game.s.cooldowns[title] -= delta
		if game.s.cooldowns[title] <= 0:
			game.s.cooldowns.erase(title)
	if run.is_empty() or game.s.room >= 0:
		return
	run.age += delta
	if run.title != "Mower race" or run.index > 0:
		run.timer -= delta
	if run.timer <= 0:
		cancel(game, "Time expired. Try again at the board.")
		return
	if run.title == "Alligator relocation" and game.car < 0:
		var gap = game.p - run.gator
		if gap.length() > 13 and gap.length() < 112 and !game.sprint:
			run.gator = game.slide(run.gator, gap.limit_length(49 * delta), 4)
	if run.title == "Handyman jobs" and run.repair > 0:
		if !can_use(game) or game.moving or game.car >= 0 or game.s.stars or game.s.energy < 12:
			run.repair = 0.0
			game.note("Repair interrupted.")
		else:
			run.repair -= delta
			if run.repair <= 0:
				game.s.energy -= 12
				next_stop(game)
				return
	if run.title in ["Mower race", "Lawn mowing"] and game.car == 0 and !game.s.stars:
		if game.engine.speed > 12 and game.p.distance_to(point()) < 22:
			next_stop(game)


func can_use(game):
	return (
		!run.is_empty() and run.title not in ["Mower race", "Lawn mowing"]
		and game.p.distance_to(point()) < 24
	)


func use_stop(game):
	if game.s.stars:
		return game.note("Lose the law first.")
	if !can_use(game) or game.car >= 0 or game.s.room >= 0:
		return
	var title = run.title
	if title == "Fighting tournament":
		return game.note("Hit on the attack cue. Dodge on the defense cue.")
	if title in ["Fishing", "Arm wrestling"]:
		return timed_action(game, "Use")
	if title == "Handyman jobs":
		if game.moving or game.s.energy < 12:
			return game.note("Stand still with at least 12 stamina to repair.")
		if run.repair <= 0:
			run.repair = 1.2 + run.tier * .35
		return
	if title == "Alligator relocation":
		if game.sprint or run.gator.distance_to(point()) > 32:
			return game.note("Walk slowly and let the gator catch up to the marker.")
	next_stop(game)


func tournament_action(game, action):
	if game.s.room >= 0 or game.car >= 0 or !can_use(game) or run.title != "Fighting tournament":
		return false
	timed_action(game, action)
	return true


func timed_action(game, action):
	if game.s.stars:
		return
	var title = run.title
	var beat_number = int((run.age + run.cue_offset) / 2)
	if run.get("last_beat", -1) == beat_number:
		return
	if title == "Arm wrestling" and game.s.energy < 10:
		return game.note("Wait for your stamina to recover.")
	run.last_beat = beat_number
	if title == "Arm wrestling":
		game.s.energy -= 10
	var expected = "Use"
	if title == "Fighting tournament":
		expected = "Dodge" if run.score % 2 else "Hit"
		game.attack_kind = "Hit"
		game.attack = .32 if action == "Hit" else 0.0
		game.dodge = .08 if action == "Dodge" else 0.0
	if action == expected and timing(game):
		run.score += 1
		if run.score >= rounds():
			finish(game)
	else:
		run.misses += 1
		if title == "Fighting tournament":
			run.guard -= 20
			game.flash = .25
			if run.guard <= 0:
				return cancel(game, "The referee calls it. Try another bout.")
		elif run.misses >= 3:
			return cancel(game, "Three missed cues. Come back for another round.")
		game.note("Missed cue. Wait for the next opening.")


func next_stop(game):
	run.index += 1
	if run.index >= run.points.size():
		finish(game)


func cancel(game, message):
	run = {}
	game.note(message)


func finish(game):
	var title = run.title
	var tier = run.tier
	var cash = 0
	var news = -1
	if title in JOBS:
		var spec = JOBS[title]
		cash = spec[1] + tier * 5 + (8 if run.complication else 0) + game.rank(3) / 2
		news = JOBS.keys().find(title)
		for attribute in spec[2]:
			gain(game.s, attribute, 5 + tier)
		if title == "Rubbish collection":
			game.add_item("Rubbish bag")
		if title == "Scrap metal collection":
			game.add_item("Scrap metal")
		game.s.respect += 1
	else:
		news = 6 + ACTIVITIES.find(title)
		match title:
			"Mower race":
				cash = 24 + tier * 5
				gain(game.s, 2, 10)
			"Fishing":
				var rare = randf() < .09 + game.rank(5) * .035
				game.add_item("Golden bass" if rare else "Bluegill")
				if rare:
					headline(game, 13)
				gain(game.s, 5, 7)
				cash = 9
			"Arm wrestling":
				gain(game.s, 0, 9)
				cash = 18 + tier * 4
			"Junk collecting":
				game.add_item("Old hubcap" if randf() < .16 + game.rank(5) * .04 else "Scrap metal")
				gain(game.s, 5, 7)
				cash = 16
			"Fighting tournament":
				gain(game.s, 4, 9)
				gain(game.s, 0, 6)
				game.s.respect += 2
				cash = 32 + tier * 5
			"Residents' cookout":
				news = 11
				game.s.respect += 3
				cash = 35 + game.rank(3) * 2
			"The midnight interview":
				news = 12
				game.s.infamy += 3
				cash = 38
	game.s.work[title] = game.s.work.get(title, 0) + 1
	game.s.cooldowns[title] = 75.0
	game.s.cash += cash
	game.s.xp += 12 + tier * 3
	headline(game, news)
	run = {}
	game.note("%s complete • +$%d" % [title, cash])
