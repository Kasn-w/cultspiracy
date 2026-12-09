static func score(board: Board) -> ScoreResult:
	var ctx := ScoreContext.new(board)
	for layer in CardEffect.Layer.values():
		for c in board.card:
			for effect in c.def.effect:
				if effect.layer == layer:
					effect.apply(c, ctx)
	return ctx.finish()
