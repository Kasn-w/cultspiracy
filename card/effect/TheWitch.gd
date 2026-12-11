class_name TheWitch extends CardEffect

func apply(me: CardInst, ctx: ScoreContext):
	var tag := []
	var target : CardInst = ctx.neighbor[me].pick_random()
	for i in ctx.neighbor[me]:
		for t in i.tags():
			if !(tag.has(t)):
				tag.append(t)
	tag = tag.filter(func(t): return !(target.tags().has(t)))
	if !tag.is_empty():
		ctx.queue({ "type": "add_tag", "card":target, "tag": tag})
