extends Control
const CARD_VIEW = preload("uid://ba3xcya0kdj1h")
signal cardClick(view:cardView)
signal string(view:cardView)
@onready var stringV: Control = $"../string"

var board:Board

func _ready() -> void:
	get_viewport().physics_object_picking_sort = true
	get_viewport().physics_object_picking_first_only = true

func clear():
	stringV.clear()
	for i in get_children():
		i.queue_free()

func updataBoard(_board:Board, _string := true):
	board = _board
	var result : ScoreResult = board.score()
	calCard(result.perCard)
	if _string:
		calString(result.perString)
	recheck()

func recheck():
	for i in get_children():
		if i is cardView:
			i.recheck()

func calCard(perCard):
	var currentCard := get_children().map(func (view:cardView): return view.card)
	for v in get_children():
		if !(board.card.has(v.card)):
			v.queue_free()
	for c in board.card:
		if !(currentCard.has(c)):
			addCard(c)
		getCardView(c).setScore(perCard[c])
	
func addCardPosition(card : CardInst, _position : Vector2):
	addCard(card)
	var c :cardView = getCardView(card)
	c.global_position = _position

func addCard(card : CardInst):
	var card_v = CARD_VIEW.instantiate()
	add_child(card_v)
	card_v.click.connect(_on_click)
	card_v.string.connect(_on_string)
	card_v.setup(card)
	card_v.global_position = Vector2(randf_range(200, 700), randf_range(200,448))
	card_v.rotation_degrees  = clamp(randfn(0.0, 6.0), -10, 10)
	z_orderCal()

func _on_click(view):
	move_child(view, -1)
	z_orderCal()
	cardClick.emit(view)

func _on_string(view):
	string.emit(view)
	
func z_orderCal():
	var i := 0
	for c in get_children():
		c.z_index = i * 5
		i += 1

func calString(perString):
	stringV.clear()
	var pair : Array[cardView] = []
	var cardV = get_children()
	for s in board.string:
		for cv in cardV:
			if (s.has(cv.card)):
				pair.append(cv)
			if pair.size() == 2:
				break
		stringV.addString(pair.duplicate(), perString[s])
		pair.clear()
		
func getCardView(target:CardInst):
	for i in get_children():
		if i.card == target:
			return i
			
func lightOn():
	for i in get_children():
		if i is cardView:
			i.shadowOn()

func lightOff():
	for i in get_children():
		if i is cardView:
			i.shadowOff()
