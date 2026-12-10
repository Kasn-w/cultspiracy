extends Node2D
const CARD_VIEW = preload("uid://ba3xcya0kdj1h")
const STRING_VIEW = preload("uid://b4ldw3x1dgmn")

var pool : cardPool
var trust := 100
var day := 0
var toDquota : = {1:30, 2:60, 3:100, 4:170, 5:250, 6:340, 7:1000}
var toDstring : = {1:3, 2:5, 3:7, 4:9, 5:10, 6:11, 7:12}
@onready var cardV: Control = $view
@onready var cutscreen: Control = $cutscreen
@onready var store_view: Control = $storeView
@onready var stringV: Control = $string

var card_own: Array[CardInst] = []
var board: Board
var storeBoard: Board
var string_view : Array[CardInst] = []
var fake_string : Line2D
var startPoint : cardView

@onready var bg: Sprite2D = $bg
@onready var hud: Control = $Hud

func _add_test():
	card_own.append(CardInst.new("res://card/cardDef/test.tres"))
	card_own.append(CardInst.new("res://card/cardDef/test2.tres"))
	card_own.append(CardInst.new("res://card/cardDef/test3.tres"))
	card_own[0].fallen = true
	
func _test_onBoard():
	cardV.updataBoard(board)

func _ready() -> void:
	pool = cardPool.new()
	pool.test()
	board = Board.new()
	storeBoard = Board.new()
	fake_string = STRING_VIEW.instantiate()
	add_child(fake_string)
	fake_string.score.visible = false
	start_day()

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
		end_day()
	elif event.is_action_pressed("ui_up"):
		var result = board.score()
		print("total", result.total)
		print("chip", result.chip)
		print("mult", result.mult)
		print("perString", result.perString)
		print("perCard", result.perCard)
		print("bad", result.bad)
		print("endOfDay", result.endOfDay)
	elif event.is_action_pressed("ui_right"):
		toggle_store()
		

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
			hud.upDate(board)
			string_view.clear()
		else:
			string_view.pop_back()

func _on_string_destroy(line: Line2D) -> void:
	var pair : Array[CardInst] = [line.point[0].card, line.point[1].card]
	board.removeString(pair)
	line.queue_free()
	cardV.updataBoard(board)
	hud.upDate(board)

func start_day():
	day += 1
	hud.newDay(toDquota[day], toDstring[day], trust)
	var drawCards = pool.drawDay(day)
	var drawInst : Array[CardInst] = []
	for defPath in drawCards:
		drawInst.append(CardInst.new(defPath))
	board.budget = toDstring[day]
	if day == 1:
		cutscreen.newDay(day)
	else: 
		cutscreen.newDay(day, drawInst)
	card_own.append_array(drawInst)
	for c in drawInst:
		board.addCard(c)
	cardV.updataBoard(board)
	hud.upDate(board)

func end_day():
	hud.clearCard()
	var result := board.score()
	for effect in result.endOfDay:
		pass
	if !(result.total > toDquota[day]):
		trust -= toDquota[day] - result.total
	
	if (trust < 0):
		fail()
	else:
		start_day()

func fail():
	pass

func _on_card_store_area_entered(area: Area2D) -> void:
	if !cardV.visible:
		var view = area.get_parent()
		if view is cardView:
			storeBoard.removeCard(view.card)
			board.addCard(view.card)
			cardV.updataBoard(board)
			hud.upDate(board)
			view.queue_free()
			store_view.updataBoard(storeBoard)
		return
	var view = area.get_parent()
	if view is cardView:
		board.removeCard(view.card)
		if !view.card.is_token:
			storeBoard.addCard(view.card)
			store_view.updataBoard(storeBoard)
		view.queue_free()
	cardV.updataBoard(board)
	hud.upDate(board)

func toggle_store():
	if store_view.visible:
		bg.modulate = Color("#ebd7c5")
		cardV.visible = true
		store_view.visible = false
	else:
		bg.modulate = Color("543e29ff")
		cardV.visible = false
		store_view.visible = true
	stringV.visible = cardV.visible

func _on_store_view_string(view: cardView) -> void:
	storeBoard.removeCard(view.card)
	store_view.updataBoard(storeBoard)
	
	board.addCard(view.card)
	cardV.updataBoard(board)
	hud.upDate(board)


func _on_hud_storage() -> void:
	toggle_store()


func _on_hud_end_day() -> void:
	end_day()


func _on_hud_guide() -> void:
	pass # Replace with function body.

func _disCardInfo(card: CardDef):
	hud.disCard(card)

func _on_view_card_click(view: cardView) -> void:
	_disCardInfo(view.card.def)


func _on_store_view_card_click(view: cardView) -> void:
	_disCardInfo(view.card.def)
