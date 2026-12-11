class_name cardView extends Control
signal click(view:cardView)
signal string(view:cardView)

enum Cat { STRUCTURE, PERSON, OMEN }
enum Tag { HARVEST, DEATH, GHOST, NIGHT, ANIMAL }
var colorTag = {Tag.HARVEST : Color("#1cc200"),
			Tag.DEATH : Color("#ba1200"),
			Tag.GHOST : Color("#aa008b"),
			Tag.NIGHT : Color("#2500c5"),
			Tag.ANIMAL : Color("#f1ae00"),
			}
var colorCat = {Cat.STRUCTURE : Color("00aaccff"),
				Cat.PERSON : Color("b46000ff"),
				Cat.OMEN : Color("000000ff"),
				}

var card:CardInst
var pullable : bool
var pull := false
var offset: Vector2
@onready var card_name: Label = $cardName
@onready var card_art: Sprite2D = $cardArt
@onready var score_label: Label = $score
@onready var card_base: Sprite2D = $cardBase

var tag_arr := []
@onready var main_tag: Sprite2D = $mainTag
@onready var tag_2: Sprite2D = $Tag2
@onready var tag_3: Sprite2D = $Tag3
@onready var tag_4: Sprite2D = $Tag4
@onready var tag_5: Sprite2D = $Tag5
@onready var main_cat: Sprite2D = $mainCat

@onready var card_shadow: Sprite2D = $cardShadow
@onready var shadow_base = card_shadow.position
var light_pos := Vector2(576.0, -300.0)

func _init(_card:CardInst = CardInst.new("res://card/cardDef/test.tres")) -> void:
	card = _card

func setup(_card:CardInst = CardInst.new("res://card/cardDef/test.tres"), _pullable := true) -> void:
	card = _card
	pullable = _pullable
	card_name.text = String(card.def.id)
	card_art.texture = load(card.def.art)
	tag_arr = [main_tag, tag_2, tag_3, tag_4, tag_5]
	main_cat.modulate = colorCat[card.def.category]
	setScore(card.def.base)
	recheck()

func setScore(score:int):
	score_label.text = str(score)

func recheck():
	var base_color := Color.WHITE
	var label_color := Color.WHITE
	if card.fallen:
		base_color = Color("#383838")
		label_color = base_color
	if card.is_token:
		base_color = Color("4f0079ff")
		score_label.label_settings.font_color = Color(1.0, 1.0, 1.0, 1.0)
		score_label.label_settings.outline_color = Color("4f0079ff")
	card_base.modulate = base_color
	card_art.modulate = base_color
	score_label.modulate = label_color
	
	for sp in tag_arr:
		sp.modulate = base_color
	var count := 0
	for tag in card.tags():
		if count >= tag_arr.size():
			break
		tag_arr[count].modulate = colorTag[tag]
		count += 1

func _process(delta: float) -> void:
	if pull and pullable:
		global_position = get_global_mouse_position() + offset
	
	var Loffset = (global_position - light_pos) * 0.03
	card_shadow.position = shadow_base + get_global_transform().basis_xform_inv(Loffset)

func _on_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			offset = global_position - get_global_mouse_position()
			pull = true
			click.emit(self)
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			string.emit(self)
	elif event is InputEventMouseButton and !event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			pull = false

func shadowOn():
	card_shadow.visible = true

func shadowOff():
	card_shadow.visible = false
