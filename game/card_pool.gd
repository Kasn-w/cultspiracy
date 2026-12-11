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
			
		],
		"Person" : [
			
		],
		"Omen" : [
			
		]
	},
	"normal" : [
		
	],
	"rare" : [
		
	],
	"discard" : [],
	"ending" : [
		
	]
}

func test():
	drawPile["starter"] = testPile.duplicate()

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
		temp.append_array(draw(3, drawPile["starter"]))
		drawPile["normal"].append_array(drawPile["starter"])
	elif day < 5:
		for i in range(3):
			if drawPile["rare"].size() > 0:
				if randf() > 0.9:
					temp.append_array(draw(1, drawPile["rare"]))
				else:
					temp.append_array(drawNormal())
			else:
				temp.append_array(drawNormal())
	elif day < 7:
		for i in range(2):
			temp.append_array(drawNormal())
		if drawPile["rare"].size() > 0:
			temp.append_array(draw(1, drawPile["rare"]))
		else: temp.append_array(drawNormal())
	elif day == 7:
		temp.append_array(drawPile["ending"])
	return temp

func addToDiscard(cards:Array):
	drawPile["discard"].append_array(cards)

func removeFromDiscard(cards:CardDef):
	drawPile["discard"].erase(cards.resource_path)

func seeDiscard() -> Array:
	return drawPile["discard"]
