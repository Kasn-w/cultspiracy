class_name NightMult extends CardEffect

@export var amount : float

func apply(me: CardInst, ctx: ScoreContext):
	ctx.night_mult = amount
