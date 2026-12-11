class_name Comet extends CardEffect

func apply(me: CardInst, ctx: ScoreContext):
	var amount := 0.0
	for i in ctx.neighbor[me]:
		amount += ctx.base[i]
	ctx.addBase(me, int(floor(amount / 2.0)))
