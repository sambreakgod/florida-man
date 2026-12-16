extends RefCounted

# Title, helpful action, consequence, street, speed, reward.
const EVENTS = [
	["Loose gator", "Lure with chips", "Escorts the gator to the swamp", 530, 20, 8],
	["Lawn feud", "Measure lawns", "Settles property dispute with jumper cables", 360, 0, 6],
	["Hot pursuit", "Flag a detour", "Sends suspect through the legal drive-through", 190, 34, 7],
	["Raccoon raid", "Trade leftovers", "Recovers garbage in historic trade deal", 530, 24, 9],
	["Ghost mower", "Pull kill cord", "Exorcises mower without voiding warranty", 190, 40, 12],
	["HOA moon landing", "Judge landing", "Awards lawn ornament a pilot license", 360, 0, 5],
	["Mullet emergency", "Hold mirror", "Restores county's most historic mullet", 190, 0, 6],
	["Sinkhole bingo", "Call bingo", "Wins bingo when fifth square vanishes", 530, 0, 8],
	["Iguana eviction", "Offer shoebox", "Relocates tenant to a two-bedroom shoebox", 360, 15, 8],
	["Wrong-way parade", "Lead parade", "Marches to the only working stop sign", 190, 21, 10],
	["Folding chair protest", "Open chair", "Ends sit-in by teaching protester to sit", 360, 0, 7],
	["Suspicious casserole", "Read label", "Identifies casserole as a former doorstop", 530, 0, 5],
	["Pelican toll booth", "Wave through", "Abolishes a toll payable in sardines", 530, 12, 11],
	[
		"Yard sale auction",
		"Appraise lamp",
		"Values haunted lamp at three extension cords",
		360,
		0,
		6
	],
	["Pool float regatta", "Tow float", "Wins landlocked regatta on technicality", 190, 25, 10]
]

var deck: Array = []


func next() -> int:
	if deck.is_empty():
		deck = range(EVENTS.size())
		deck.shuffle()
	return deck.pop_back()
