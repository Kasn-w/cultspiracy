class_name cardPool extends RefCounted

var testPile := [
	"res://card/cardDef/test2.tres",
	"res://card/cardDef/test3.tres",
	"res://card/cardDef/test.tres",
	"res://card/cardDef/test.tres",
	"res://card/cardDef/test.tres"
]

var drawPile := {
	"starter" : {
		"Struture" : [
			"res://card/cardDef/starter/barn.tres",
			"res://card/cardDef/starter/oldWell.tres",
			"res://card/cardDef/starter/scarecrow.tres"
		],
		"Person" : [
			"res://card/cardDef/starter/mpFarmhand.tres",
			"res://card/cardDef/starter/oldFarmer.tres",
			"res://card/cardDef/starter/window.tres"
		],
		"Omen" : [
			"res://card/cardDef/starter/blackDog.tres",
			"res://card/cardDef/starter/clowFlock.tres",
			"res://card/cardDef/starter/deadCalf.tres"
		]
	},
	"normal" : [
		"res://card/cardDef/normal/angrySpirit.tres",
		"res://card/cardDef/normal/bloodMoon.tres",
		"res://card/cardDef/normal/brokenGlass.tres",
		"res://card/cardDef/normal/churchBell.tres",
		"res://card/cardDef/normal/cuckoo.tres",
		"res://card/cardDef/normal/grangeHall.tres",
		"res://card/cardDef/normal/lostChild.tres",
		"res://card/cardDef/normal/southWind.tres",
		"res://card/cardDef/normal/theWitch.tres"
	],
	"rare" : [
		"res://card/cardDef/rare/comet.tres",
		"res://card/cardDef/rare/crossroads.tres",
		"res://card/cardDef/rare/speaker.tres",
		"res://card/cardDef/rare/townCrier.tres"
	],
	"discard" : [],
	"ending" : [
		
	]
}

func test():
	drawPile["starter"] = testPile.duplicate()

func drawRandom(amount:int):
	var temp = []
	drawPile["normal"].append_array(drawPile["rare"])
	var pile = drawPile["normal"]
	for i in range(amount):
		if !(pile.size() > 0): break
		var pick = pile.pick_random()
		temp.append(pick)
		pile.erase(pick)
	return temp

func draw(amount:int, pile:Array) -> Array:
	var temp = []
	for i in range(amount):
		if !(pile.size() > 0): break
		var pick = pile.pick_random()
		temp.append(pick)
		pile.erase(pick)
	return temp

func drawNormal():
	if drawPile["normal"].size() > 0:
		return draw(1, drawPile["normal"])
	else:
		return draw(1, drawPile["discard"])

func drawDay(day:int):
	var temp = []
	if day == 1:
		temp.append_array(draw(1, drawPile["starter"]["Struture"]))
		temp.append_array(draw(1, drawPile["starter"]["Person"]))
		temp.append_array(draw(1, drawPile["starter"]["Omen"]))
		drawPile["normal"].append_array(drawPile["starter"]["Struture"])
		drawPile["normal"].append_array(drawPile["starter"]["Person"])
		drawPile["normal"].append_array(drawPile["starter"]["Omen"])
	elif day < 5:
		for i in range(3):
			if drawPile["rare"].size() > 0:
				if randf() > 0.9:
					temp.append_array(draw(1, drawPile["rare"]))
				else:
					temp.append_array(drawNormal())
			else:
				temp.append_array(drawNormal())
	else:
		for i in range(2):
			temp.append_array(drawNormal())
		if drawPile["rare"].size() > 0:
			temp.append_array(draw(1, drawPile["rare"]))
		else: temp.append_array(drawNormal())
	#elif day == 7:
		#temp.append_array(drawPile["ending"])
	return temp

func addToDiscard(cards:Array):
	drawPile["discard"].append_array(cards)

func removeFromDiscard(cards:CardDef):
	drawPile["discard"].erase(cards.resource_path)

func seeDiscard() -> Array:
	return drawPile["discard"]
