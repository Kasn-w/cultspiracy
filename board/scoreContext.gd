class_name ScoreContext extends RefCounted
enum Tag { HARVEST, DEATH, GHOST, NIGHT, ANIMAL }

var board: Board
var neighbor: Dictionary
var group: Dictionary

var base := {}
var cap := {}
var counts_fallen : Array[CardInst] = []
var mult := 0.0

func _init(_board: Board):
	board = _board
	for c in board.card:
		if c.fallen:
			base[c] = 0
		else:
			base[c] = c.def.base
		cap[c] = c.def.cap
	_neighbor()

func _neighbor():
	for c in board.card:
		neighbor[c] = []
		for s in board.string:
			if (c in s):
				neighbor[c].append_array(s.filter(func(card): return card != c))

func _group():
	for tag in Tag.values():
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
	
	group["classic"] = []
	for c in board.card:
		var check := [c.def.category]
		var cString := []
		for n in neighbor[c]:
			if check.has(n.def.category):
				break
			cString.append_array(board.string.filter(func (x): return x.has(c) and x.has(n)))
			check.append(n.def.category)
			for ni in neighbor[n]:
				if neighbor[ni].has(c):
					if check.has(ni.def.category):
						break
					cString.append_array(board.string.filter(func (x): return x.has(n) and x.has(ni)))
					cString.append_array(board.string.filter(func (x): return x.has(ni) and x.has(c)))
					check.append(ni.def.category)
		if cString.size() == 3:
			for s in cString:
				if !(group["classic"].has(s)):
					group["classic"].append(s)
		

func _searchGroup(tag, c:CardInst, store:Array):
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
	harvest_group()
	death_group()
	night_group()
	var result = ScoreResult.new()
	result.mult = 1.0 + mult
	result.perCard = base
	for s in board.string:
		var time = 1
		if group["classic"].has(s):
			time = 2
		var sum = base[s[0]] + base[s[1]]
		result.perString[s] = sum * time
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

func harvest_group():
	for g in group[Tag.HARVEST]:
		var bonus = g.size()
		for c in g:
			if !c.fallen:
				base[c] += bonus

func death_group():
	for g in group[Tag.DEATH]:
		var bonus: Array[CardInst] = []
		for c in g:
			for n in neighbor[c]:
				if !(bonus.has(n)) and ((n.fallen) or (counts_fallen.has(n))):
					bonus.append(n)
		for c in g:
			if !c.fallen:
				base[c] += (bonus.size() * 5)

func night_group():
	var bonus = []
	for g in group[Tag.NIGHT]:
		for c in g:
			if !bonus.has(c.def.category):
				bonus.append(c.def.category)
	mult += (bonus.size() * 0.25)
