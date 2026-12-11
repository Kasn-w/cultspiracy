class_name MultScaling extends CardEffect

@export var amount : float
@export var targetCat : Array[Cat]
@export var targetTag : Array[Tag]

func apply(me: CardInst, ctx: ScoreContext):
	var select: Array[CardInst] = []
	for i in ctx.neighbor[me]:
		if targetTag.any(func(t): return i.tags().has(Tag.values()[t])):
			if !(select.has(i)): select.append(i)
		if targetCat.any(func(c): return i.def.category == c):
			if !(select.has(i)): select.append(i)
	ctx.addMult(select.size() * amount)
