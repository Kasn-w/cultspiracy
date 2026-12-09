class_name CardEffect extends Resource
enum Layer { TAGC, FALLEN, CAP, BASE, LATE_BASE, MULT }

@export var layer: Layer
#func apply(_self_card: CardInst, _ctx: ScoreContext) -> void: pass
