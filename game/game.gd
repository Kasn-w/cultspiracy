extends Node2D
const CARD_VIEW = preload("uid://ba3xcya0kdj1h")

@onready var view: Control = $view

var card_own: Array[CardInst] = []
var board: Board
var string_view : Array[CardInst] = []

func _add_test():
	card_own.append(CardInst.new("res://card/cardDef/test.tres"))
	card_own.append(CardInst.new("res://card/cardDef/test2.tres"))
	card_own.append(CardInst.new("res://card/cardDef/test3.tres"))

func _test_onBoard():
	for c in board.card:
		view.addCard(c)

func _ready() -> void:
	board = Board.new()
	board.budget = 3

func _process(delta: float) -> void:
	if string_view.size() == 1:
		pass

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_add_test()
		board.card.append_array(card_own)
		_test_onBoard()
	elif event.is_action_pressed("ui_down"):
		print(string_view)
		print(board.card)
		print(board.string)


func _on_view_string(view: cardView) -> void:
	if string_view.size() > 0:
		if view.card == string_view[0]:
			string_view.clear()
			return
	
	if board.validation(view.card, true):
		string_view.append(view.card)
	
	if string_view.size() == 2:
		var success = board.addString(string_view.duplicate())
		if success:
			string_view.clear()
		else:
			string_view.pop_back()

#func _check_card_cap(card: CardInst):
	#board
