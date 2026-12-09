static func score(board: Board):
	var ctx := ScoreContext.new(board)
	for layer in CardEffect.Layer.values():
		for c in board.cards:
			if c.def.effect and c.def.effect.layer == layer:
				c.def.effect.apply(c, ctx)
	return ctx.finish()
