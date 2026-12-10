class_name CardDef extends Resource
enum Cat { STRUCTURE, PERSON, OMEN }
enum Tag { HARVEST, DEATH, GHOST, NIGHT, ANIMAL }

@export var id: StringName
@export var art: String
@export var category: Cat
@export var base_tags: Array[Tag]
@export var base: int
@export var cap: int = 3
@export var effect_text: String
@export var effect: Array[CardEffect]
