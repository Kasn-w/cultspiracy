extends Node2D
const CARD_VIEW = preload("uid://ba3xcya0kdj1h")
const STRING_VIEW = preload("uid://b4ldw3x1dgmn")

var pool : cardPool
var trust := 100
var day := 0
var toDquota : = {1:25, 2:60, 3:130, 4:340, 5:550, 6:790, 7:1500}
var toDstring : = {1:3, 2:5, 3:7, 4:9, 5:11, 6:13, 7:15}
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
@onready var transition_bg: Sprite2D = $CanvasLayer/transitionBG
var inCutscreen := false

#endday
var Endresult : ScoreResult
var EndfallCard : Dictionary
var Endprotected := 0

@onready var guide: Control = $Guide

func _add_test():
	card_own.append(CardInst.new("res://card/cardDef/test.tres"))
	card_own.append(CardInst.new("res://card/cardDef/test2.tres"))
	card_own.append(CardInst.new("res://card/cardDef/test3.tres"))
	card_own[0].fallen = true
	
func _test_onBoard():
	cardV.updataBoard(board)

func _ready() -> void:
	guide.off()
	pool = cardPool.new()
	#pool.test()
	board = Board.new()
	storeBoard = Board.new()
	fake_string = STRING_VIEW.instantiate()
	add_child(fake_string)
	fake_string.score.visible = false
	var tween = create_tween()
	tween.tween_property(transition_bg, "modulate", Color(0.0, 0.0, 0.0, 0.0), 1.3)
	await tween.finished
	start_day()

func _process(delta: float) -> void:
	if string_view.size() == 1:
		if !fake_string.visible:
			fake_string.visible = true
		fake_string.points = PackedVector2Array([startPoint.global_position, get_global_mouse_position()])
	elif fake_string.visible:
		fake_string.visible = false

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		guide.off()
	elif event.is_action_pressed("ui_up"):
		var result = board.score()
		print("total", result.total)
		print("chip", result.chip)
		print("mult", result.mult)
		print("perString", result.perString)
		print("perCard", result.perCard)
		print("bad", result.bad)
		print("endOfDay", result.endOfDay)
	elif event.is_action_pressed("storage"):
		toggle_store()
	elif event.is_action_pressed("endday"):
		end_day()
		

func _on_view_string(view: cardView) -> void:
	if string_view.size() > 0:
		if view.card == string_view[0]:
			string_view.clear()
			Sound.rplay("buttonlow")
			return
	
	if board.validation(view.card, true):
		if string_view.size() > 2:
			string_view.clear()
		string_view.append(view.card)
		startPoint = cardV.getCardView(string_view[0])
		Sound.rplay("pin")
	else:
		Sound.play("error", randf_range(0.95,1.0))
	
	if string_view.size() == 2:
		var success = board.addString(string_view.duplicate())
		if success:
			cardV.updataBoard(board)
			hud.upDate(board)
			string_view.clear()
		else:
			string_view.pop_back()
	elif string_view.size() > 2:
		string_view.clear()

func _on_string_destroy(line: Line2D) -> void:
	Sound.rplay("buttonlow")
	var pair : Array[CardInst] = [line.point[0].card, line.point[1].card]
	board.removeString(pair)
	line.queue_free()
	cardV.updataBoard(board)
	hud.upDate(board)

func start_day():
	inCutscreen = true
	cardV.visible = false
	store_view.visible = false
	stringV.visible = cardV.visible
	day += 1
	hud.newDay(toDquota[day], toDstring[day], trust)
	var drawCards = pool.drawDay(day)
	var drawInst : Array[CardInst] = []
	pool.addToDiscard(drawCards)
	for defPath in drawCards:
		drawInst.append(CardInst.new(defPath))
	board.budget = toDstring[day]
	cutscreen.newDay(day, drawInst)

func _on_cutscreen_selected(_selected: Array[CardInst], sel:bool) -> void:
	inCutscreen = false
	cardV.visible = true
	store_view.visible = false
	stringV.visible = cardV.visible
	if sel:
		cutscreen.offAfterSelect()
		card_own.append_array(_selected)
		for c in _selected:
			pool.removeFromDiscard(c.def)
			storeBoard.addCard(c)
		store_view.updataBoard(storeBoard, false)
		cardV.updataBoard(board)
		hud.upDate(board)
	else:
		for i in _selected:
			EndfallCard["new"].erase(i)
		await cutscreen.offAfterSelectFallen()
		_endFinish()

func _endFinish():
	for c in card_own:
		c.fallen = false
	
	for c in EndfallCard["new"]:
		c.fallen = true
	for c in EndfallCard["old"]:
		c.fallen = true
	if !(Endresult.total > toDquota[day]):
		trust -= toDquota[day] - Endresult.total
	if (trust < 0):
		fail()
	else:
		if day == 7:
			var tween = create_tween()
			tween.tween_property(transition_bg, "modulate", Color("#ffffff"), 0.8)
			await tween.finished
			await get_tree().create_timer(0.3).timeout
			get_tree().change_scene_to_file("res://transition/win.tscn")
			return
		start_day()

func end_day():
	inCutscreen = true
	Sound.play("speakerclack")
	await cutscreen.onBlackScreen()
	hud.clearCard()
	cardV.visible = false
	store_view.visible = false
	stringV.visible = cardV.visible
	if board.card.is_empty():
		trust -= toDquota[day]
		if (trust < 0):
			fail()
		else:
			start_day()
		return
	Endresult = board.score()
	EndfallCard = fallen(Endresult)
	Endprotected = 0
	for token in Endresult.perCard.keys().filter(func(c): return c.is_token):
		if (Endresult.perString.keys().filter(func(pair): return pair.has(token))).is_empty():
			board.removeCard(token)
	
	for effect in Endresult.endOfDay:
		if effect["type"] == "protected":
			Endprotected = effect["amount"]
		elif effect["type"] == "spawn_token":
			var token : CardInst
			if effect["card"]["cat"] == 0:
				token = CardInst.new("res://card/cardDef/token/ghost_structure.tres")
			elif effect["card"]["cat"] == 1:
				token = CardInst.new("res://card/cardDef/token/ghost_person.tres")
			else:
				token = CardInst.new("res://card/cardDef/token/ghost_omen.tres")
			token.is_token = true
			if effect["card"]["tag"] != null:
				token.extra_tags.append(effect["card"]["tag"])
			board.addCard(token)
		elif effect["type"] == "add_tag":
			effect["card"].extra_tags.append_array(effect["tag"])
			
	if Endprotected > 0:
		cutscreen.endDay(EndfallCard["new"], Endprotected)
	else:
		_endFinish()

func fallen(result:ScoreResult) -> Dictionary:
	var fallcount = int(floor(card_own.size() / 4.0))
	if fallcount < 1: fallcount = 1
	var temp := {}
	var new : Array[CardInst] = []
	var old : Array[CardInst] = []
	var failsafe = 0
	while new.size() < fallcount and failsafe < 50:
		failsafe += 1
		var pick : CardInst = result.perCard.keys().pick_random()
		if pick.fallen or result.perString.keys().filter(func(pair): return pair.has(pick)).is_empty() or pick.def.id == &"Black Dog":
			continue
		if !(new.has(pick)):
			new.append(pick)
	
	for c in result.perCard.keys():
		if result.perString.keys().filter(func(pair): return pair.has(c)).is_empty():
			continue
		if c.fallen:
			old.append(c)
	temp["new"] = new
	temp["old"] = old
	return temp

func fail():
	var tween = create_tween()
	tween.tween_property(transition_bg, "modulate", Color(0.0, 0.0, 0.0, 1.0), 0.8)
	await tween.finished
	get_tree().change_scene_to_file("res://transition/fail.tscn")

func _on_card_store_area_entered(area: Area2D) -> void:
	if inCutscreen:
		var view = area.get_parent()
		if view is cardView:
			cutscreen._on_sview_string(view)
		return
	Sound.play("pickup", randf_range(0.5,0.6))
	if !cardV.visible:
		var view = area.get_parent()
		if view is cardView:
			storeBoard.removeCard(view.card)
			board.addCard(view.card)
			cardV.updataBoard(board)
			hud.upDate(board)
			view.queue_free()
			store_view.updataBoard(storeBoard, false)
		return
	var view = area.get_parent()
	if view is cardView:
		board.removeCard(view.card)
		if !view.card.is_token:
			storeBoard.addCard(view.card)
			store_view.updataBoard(storeBoard, false)
		view.queue_free()
	cardV.updataBoard(board)
	hud.upDate(board)

func toggle_store():
	Sound.rplay("storage")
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
	Sound.play("pickup", randf_range(0.5,0.6))
	storeBoard.removeCard(view.card)
	store_view.updataBoard(storeBoard, false)
	
	board.addCard(view.card)
	cardV.updataBoard(board)
	hud.upDate(board)


func _on_hud_storage() -> void:
	if !inCutscreen:
		toggle_store()


func _on_hud_end_day() -> void:
	if !inCutscreen:
		Sound.play("button")
		end_day()


func _on_hud_guide() -> void:
	Sound.rplay("button")
	guide.toggle()

func _disCardInfo(card: CardDef):
	hud.disCard(card)

func _on_view_card_click(view: cardView) -> void:
	Sound.play("pickup", randf_range(0.6,1.6))
	_disCardInfo(view.card.def)

func _on_store_view_card_click(view: cardView) -> void:
	Sound.play("pickup", randf_range(0.6,1.6))
	_disCardInfo(view.card.def)

func _on_sview_card_click(view: cardView) -> void:
	Sound.play("pickup", randf_range(0.6,1.6))
	_disCardInfo(view.card.def)

func _on_fall_view_card_click(view: cardView) -> void:
	Sound.play("pickup", randf_range(0.6,1.6))
	_disCardInfo(view.card.def)
