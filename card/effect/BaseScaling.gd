class_name BaseScaling extends CardEffect

@export var toSelf : bool
@export var all : bool
@export var amount : int
@export var targetCat : Array[Cat]
@export var targetTag : Array[Tag]

func apply(me: CardInst, ctx: ScoreContext):
	var select: Array[CardInst] = []
	if all:
		for i in ctx.board.card:
			if targetTag.any(func(t): return i.tags().has(Tag.values()[t])):
				if !(select.has(i)): select.append(i)
			if targetCat.any(func(c): return i.def.category == c):
				if !(select.has(i)): select.append(i)
	else:
		for i in ctx.neighbor[me]:
			if targetTag.any(func(t): return i.tags().has(Tag.values()[t])):
				if !(select.has(i)): select.append(i)
			if targetCat.any(func(c): return i.def.category == c):
				if !(select.has(i)): select.append(i)
	if toSelf:
		ctx.addBase(me, select.size() * amount)
	else:
		for c in select:
			ctx.addBase(c, amount)
