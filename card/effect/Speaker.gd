class_name Speaker extends CardEffect

@export var amount : float

func apply(me: CardInst, ctx: ScoreContext):
	var select : Array[CardInst] = []
	for i in ctx.neighbor[me]:
		if !(select.has(i)) and i.fallen:
			select.append(i)
	for c in select:
		ctx.addBase(c, int(floor(c.def.base * amount)))
