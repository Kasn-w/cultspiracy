class_name CardEffect extends Resource
enum Cat { STRUCTURE, PERSON, OMEN }
enum Tag { HARVEST, DEATH, GHOST, NIGHT, ANIMAL }
enum Layer { FALLEN, CAP, BASE, LATE_BASE, MULT, ENDDAY }

@export var layer: Layer
func apply(_self_card: CardInst, _ctx: ScoreContext) -> void: pass
