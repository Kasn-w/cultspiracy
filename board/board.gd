class_name Board extends RefCounted
const scorer = preload("res://board/scorer.gd")

var card : Array[CardInst]
var emptyC := CardInst.new("res://card/cardDef/test.tres")
var string : Array
var budget : int

func validation(checked_card: CardInst = null, first: bool = false):
	if checked_card != null:
		if (!(card.has(checked_card))) or (string.size() == budget):
			return false
	
	if first:
		card.append(emptyC)
		string.append([checked_card, emptyC])
		if validation() == false:
			card.pop_back()
			string.pop_back()
			return false
		card.pop_back()
		string.pop_back()
		return true
	else:
		if scorer.score(self).bad.size() > 0:
			return false
		return true

func addCard(_card: CardInst):
	if !(card.has(_card)):
		card.append(_card)

func addString(pair: Array[CardInst]):
	for s in string:
		if _checkPair(pair, s):
			return false
	string.append(pair)
	if validation() == false:
		string.pop_back()
		return false
	return true

func removeCard(_card: CardInst):
	card.erase(_card)
	for s in string.filter(func(pair): return pair.has(_card)):
		removeString(s)

func removeString(pair: Array[CardInst]):
	for s in string:
		if _checkPair(pair, s):
			string.erase(s)
			return

func _checkPair(a:Array[CardInst],b:Array[CardInst]):
	var flag := false
	if b.has(a[0]) and b.has(a[1]):
		flag = true
	return flag

func score() -> ScoreResult:
	return scorer.score(self)
