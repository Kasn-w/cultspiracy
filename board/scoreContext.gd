class_name ScoreContext extends RefCounted
enum Cat { STRUCTURE, PERSON, OMEN }
enum Tag { HARVEST, DEATH, GHOST, NIGHT, ANIMAL }

var board: Board
var neighbor: Dictionary
var group: Dictionary
var end_actions: Array[Dictionary] = []

var base := {}
var cap := {}
var counts_fallen : Array[CardInst] = []
var mult := 0.0
var night_mult := 0.25

func _init(_board: Board):
	board = _board
	for c in board.card:
		if c.fallen:
			base[c] = 0
		else:
			base[c] = c.def.base
		cap[c] = c.def.cap
	_neighbor()
	_group()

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
				continue
			cString.append_array(board.string.filter(func (x): return x.has(c) and x.has(n)))
			check.append(n.def.category)
			for ni in neighbor[n]:
				if neighbor[ni].has(c):
					if check.has(ni.def.category):
						continue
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

func addBase(card: CardInst, amount:int):
	base[card] += amount

func addCap(card: CardInst, amount:int):
	cap[card] += amount

func addMult(amount:float):
	mult += amount

func addCountFallen(card: CardInst):
	counts_fallen.append(card)

func queue(action:Dictionary):
	end_actions.append(action)

func finish():
	harvest_group()
	death_group()
	night_group()
	ghost_group()
	animal_group()
	#jank
	var cometCheck := board.card.filter(func(c): return c.def.id == &"Comet")
	if cometCheck.size() > 0:
		var amount := 0.0
		var cometCard : CardInst = cometCheck[0]
		for i in neighbor[cometCard]:
			amount += base[i]
		addBase(cometCard, int(floor(amount / 2.0)))
	
	var speakerCheck := board.card.filter(func(c): return c.def.id == &"Speaker")
	var select : Array[CardInst] = []
	if speakerCheck.size() > 0:
		var speakerCard : CardInst = speakerCheck[0]
		for i in neighbor[speakerCard]:
			if !(select.has(i)) and (i.fallen or counts_fallen.has(i)):
				select.append(i)
		for c in select:
			base[c] += int(floor(c.def.base * 0.5))
	##endJank
	
	var result = ScoreResult.new()
	result.mult = 1.0 + mult
	result.perCard = base
	for s in board.string:
		var time = 1
		var sum = base[s[0]] + base[s[1]]
		if group["classic"].has(s):
			time = 2
		result.perString[s] = {"Score":sum * time, "time":time}
		result.chip += sum * time
	result.total = result.chip * result.mult
	result.bad = over_cap()
	result.endOfDay = end_actions
	return result

func over_cap():
	var bad : Array[CardInst] = []
	for c in board.card:
		if neighbor[c].size() > cap[c]:
			bad.append(c)
	return bad

func harvest_group():
	var speakerCheck := board.card.filter(func(c): return c.def.id == &"Speaker")
	var select : Array[CardInst] = []
	if speakerCheck.size() > 0:
		var speakerCard : CardInst = speakerCheck[0]
		for i in neighbor[speakerCard]:
			if !(select.has(i)) and (i.fallen or counts_fallen.has(i)):
				select.append(i)
	
	for g in group[Tag.HARVEST]:
		var bonus : int = g.size() * 2
		for c in g:
			if !c.fallen:
				base[c] += bonus
			elif select.has(c):
				base[c] += (bonus / 2)


func death_group():
	var speakerCheck := board.card.filter(func(c): return c.def.id == &"Speaker")
	var select : Array[CardInst] = []
	if speakerCheck.size() > 0:
		var speakerCard : CardInst = speakerCheck[0]
		for i in neighbor[speakerCard]:
			if !(select.has(i)) and (i.fallen or counts_fallen.has(i)):
				select.append(i)
	
	for g in group[Tag.DEATH]:
		var bonus: Array[CardInst] = []
		for c in g:
			for n in neighbor[c]:
				if !(bonus.has(n)) and ((n.fallen) or (counts_fallen.has(n))):
					bonus.append(n)
		for c in g:
			if !c.fallen:
				base[c] += (bonus.size() * 4)
			elif select.has(c):
				base[c] += (bonus.size() * 2)

func night_group():
	var bonus = []
	for g in group[Tag.NIGHT]:
		for c in g:
			if !bonus.has(c.def.category):
				bonus.append(c.def.category)
	mult += (bonus.size() * night_mult)

func ghost_group():
	var tag = []
	for c in board.card.filter(func (c): return c.tags().has(Tag.GHOST)):
		if c.is_token:
			continue
		for n in neighbor[c]:
			for t in n.tags():
				if !tag.has(t):
					tag.append(t)
		if neighbor[c].size() > 0:
			var categoryS = Cat.values().pick_random()
			var tagfilter = tag.duplicate().filter(func(t): return !(t == 2))
			var tagS = tagfilter.pick_random() if tagfilter.size() > 0 else null
			queue({ "type": "spawn_token", "card": {"cat": categoryS, "tag": tagS}})
		tag.clear()

func animal_group():
	var animal_arr : Array[CardInst] = []
	for g in group[Tag.ANIMAL]:
		for c in g:
			if !animal_arr.has(c):
				animal_arr.append(c)
	if animal_arr.size() > 0:
		queue({ "type": "protected", "amount": int(floor(animal_arr.size() / 2.0))})
