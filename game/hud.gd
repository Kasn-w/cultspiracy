extends Control
enum Cat { STRUCTURE, PERSON, OMEN }
enum Tag { HARVEST, DEATH, GHOST, NIGHT, ANIMAL }
signal storage
signal endDay
signal guide

@onready var card_name: Label = $CanvasLayer/cardName
@onready var card_effect_text: Label = $CanvasLayer/cardEffect_text
@onready var quota: Label = $CanvasLayer/quota
@onready var total: Label = $CanvasLayer/total
@onready var trust: Label = $CanvasLayer/trust
@onready var string: Label = $CanvasLayer/string
@onready var chip: Label = $CanvasLayer/chip
@onready var mult: Label = $CanvasLayer/mult

var budget : int = 0

func disCard(card: CardDef):
	card_name.text = card.id
	card_effect_text.text = "Base point: " + str(card.base) + "\n"
	card_effect_text.text += "Category: " + Cat.keys()[card.category] + "\n"
	if card.base_tags.size() > 0:
		card_effect_text.text += "Tag: " + Tag.keys()[card.base_tags[0]] + "\n"
	else:
		card_effect_text.text += "Tag: None" + "\n"
	card_effect_text.text += card.effect_text

func clearCard():
	card_name.text = ""
	card_effect_text.text = ""

func newDay(_quota:int, _budget:int, _trust:int):
	quota.text = str(_quota)
	trust.text = str(_trust)
	budget = _budget

func upDate(board: Board):
	var result = board.score()
	total.text = str(result.total)
	chip.text = str(int(floor(result.chip)))
	mult.text = str(result.mult)
	string.text = str(budget - result.perString.size())
	

func _on_storage_pressed() -> void:
	storage.emit()


func _on_end_day_pressed() -> void:
	endDay.emit()


func _on_guide_pressed() -> void:
	guide.emit()
