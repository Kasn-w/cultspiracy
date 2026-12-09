class_name ScoreContext extends RefCounted

var board: Board
var neighbor: Dictionary
var group: Dictionary

var base := {}
var cap := {}
var counts_fallen := {}
var mult := 0.0

func _init(_board: Board):
	board = _board
	for c in board.card:
		if c.fallen:
			base[c] = 0
		else:
			base[c] = c.def.base
		cap[c] = c.def.cap
		counts_fallen[c] = c.fallen
	_neighbor()

func _neighbor():
	for c in board.card:
		neighbor[c] = []
		for s in board.string:
			if (c in s):
				neighbor[c].append_array(s.filter(func(card): return card != c))

func _group():
	for tag in CardDef.Tag.values():
		group[tag] = []
		for c in board.card.filter(func(card): return tag in card.tags()):
			var _temp = _searchGroup(tag, c, [])
			if _temp.size() < 2:
				continue
			
			var flag := true
			for g in group[tag]:
				var same := false
				if (g.size() == _temp.size()):
					same = true
					for card in g:
						if !(card in _temp):
							same = false
							break
				if same:
					flag = false
			
			if flag:
				group[tag].append(_temp)

func _searchGroup(tag, c, store:Array):
	if !(tag in c.tags()):
		return store
	store.append(c)
	for n in neighbor[c]:
		if n in store:
			continue
		store = _searchGroup(tag, n, store)
	return store

func addBase(card: CardInst):
	pass
	
func finish():
	_group()
	var result = ScoreResult.new()
	result.mult = 1.0 + mult
	result.perCard = base
	for s in board.string:
		var sum = base[s[0]] + base[s[1]]
		result.perString[s] = sum
		result.chip += sum
	result.total = result.chip * result.mult
	result.bad = over_cap()
	return result

func over_cap():
	var bad : Array[CardInst] = []
	for c in board.card:
		if neighbor[c].size() > cap[c]:
			bad.append(c)
	return bad
