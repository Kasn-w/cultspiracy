class_name GrangeHall extends CardEffect

func apply(me: CardInst, ctx: ScoreContext):
	var tag := []
	for i in ctx.neighbor[me]:
		for t in i.tags():
			if !(tag.has(t)):
				tag.append(t)
	tag = tag.filter(func(t): return !(me.tags().has(t)))
	if !tag.is_empty():
		ctx.queue({ "type": "add_tag", "card":me, "tag": tag})
