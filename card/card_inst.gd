class_name CardInst extends Resource
enum Cat { STRUCTURE, PERSON, OMEN }
enum Tag { HARVEST, DEATH, GHOST, NIGHT, ANIMAL }

var def: CardDef
var extra_tags: Array[Tag] = []
var fallen := false
var protected := false
var is_token := false
func tags() -> Array: return def.base_tags + extra_tags

func _init(defPath) -> void:
	def = load(defPath) as CardDef
