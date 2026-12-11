class_name Loner extends CardEffect

@export var amount : int

func apply(me: CardInst, ctx: ScoreContext):
	if ctx.neighbor[me].size() == 1:
		ctx.addBase(me, amount)
