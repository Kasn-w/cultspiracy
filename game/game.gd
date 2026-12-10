extends Node2D
const CARD_VIEW = preload("uid://ba3xcya0kdj1h")
const STRING_VIEW = preload("uid://b4ldw3x1dgmn")

var day := 1
var toDquota : = {1:30, 2:60, 3:100, 4:170, 5:250, 6:340, 7:1000}
var toDstring : = {1:3, 2:5, 3:7, 4:9, 5:10, 6:11, 7:12}
@onready var cardV: Control = $view
@onready var cutscreen: Control = $cutscreen

var card_own: Array[CardInst] = []
var card_store: Array[CardInst] = []
var board: Board
var string_view : Array[CardInst] = []
var fake_string : Line2D
var startPoint : cardView

func _add_test():
	card_own.append(CardInst.new("res://card/cardDef/test.tres"))
	card_own.append(CardInst.new("res://card/cardDef/test2.tres"))
	card_own.append(CardInst.new("res://card/cardDef/test3.tres"))
	card_own[0].fallen = true
	
func _test_onBoard():
	cardV.updataBoard(board)

func _ready() -> void:
	board = Board.new()
	board.budget = 5
	fake_string = STRING_VIEW.instantiate()
	add_child(fake_string)
	fake_string.score.visible = false
	cutscreen.newDay(day)

func _process(delta: float) -> void:
	if string_view.size() == 1:
		if !fake_string.visible:
			fake_string.visible = true
		fake_string.points = PackedVector2Array([startPoint.global_position, get_global_mouse_position()])
	elif fake_string.visible:
		fake_string.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_accept"):
		_add_test()
		for c in card_own:
			board.addCard(c)
		_test_onBoard()
	elif event.is_action_pressed("ui_down"):
		print(string_view)
		print(board.card)
		print(board.string)
	elif event.is_action_pressed("ui_up"):
		var result = board.score()
		print("total", result.total)
		print("chip", result.chip)
		print("mult", result.mult)
		print("perString", result.perString)
		print("perCard", result.perCard)
		print("bad", result.bad)
		print("endOfDay", result.endOfDay)
		


func _on_view_string(view: cardView) -> void:
	if string_view.size() > 0:
		if view.card == string_view[0]:
			string_view.clear()
			return
	
	if board.validation(view.card, true):
		string_view.append(view.card)
		startPoint = cardV.getCardView(string_view[0])
	
	if string_view.size() == 2:
		var success = board.addString(string_view.duplicate())
		if success:
			cardV.updataBoard(board)
			string_view.clear()
		else:
			string_view.pop_back()

func _on_string_destroy(line: Line2D) -> void:
	var pair : Array[CardInst] = [line.point[0].card, line.point[1].card]
	board.removeString(pair)
	line.queue_free()
	cardV.updataBoard(board)


func end_day():
	var result := board.score()
	for effect in result.endOfDay:
		pass


func _on_card_store_area_entered(area: Area2D) -> void:
	var view = area.get_parent()
	if view is cardView:
		board.removeCard(view.card)
		if !view.card.is_token:
			card_store.append(view.card)
		view.queue_free()
	cardV.updataBoard(board)
