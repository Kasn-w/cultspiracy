class_name SouthWind extends CardEffect

func apply(me: CardInst, ctx: ScoreContext):
	var tag := [0]
	var pool:= ctx.board.card.filter(func(c): return !(c.tags().has(0)))
	var target : CardInst
	if pool.size() > 0:
		target = pool.pick_random()
		ctx.queue({ "type": "add_tag", "card":target, "tag": tag})
