class_name CrossRoad extends CardEffect

@export var amount : float

func apply(me: CardInst, ctx: ScoreContext):
	var tag := []
	for i in ctx.neighbor[me]:
		for t in i.tags():
			if !(tag.has(t)):
				tag.append(t)
	ctx.addMult(tag.size() * amount)
