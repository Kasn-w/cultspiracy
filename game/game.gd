extends Node2D
const CARD_VIEW = preload("uid://ba3xcya0kdj1h")
@onready var view: Control = $view

var card_own: Array[CardInst] = []
var board: Board

func _add_test():
	card_own.append(CardInst.new("res://card/cardDef/test.tres"))
	card_own.append(CardInst.new("res://card/cardDef/test2.tres"))
	card_own.append(CardInst.new("res://card/cardDef/test3.tres"))

func _test_onBoard():
	for c in board.card:
		view.addCard(c)

func _ready() -> void:
	board = Board.new()

func _process(delta: float) -> void:
	pass

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_add_test()
		board.card.append_array(card_own)
		_test_onBoard()


func _on_view_string(view: cardView) -> void:
	print(view.card)
