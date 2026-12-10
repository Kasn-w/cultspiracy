extends Control
signal selected(_selected:Array[CardInst])

@onready var black_bg: Sprite2D = $CanvasLayer/blackBG
@onready var day: Label = $CanvasLayer/day
@onready var timer: Timer = $Timer
@onready var sview: Control = $CanvasLayer/Sview
@onready var selectedBoard:Board = Board.new()
@onready var transition_bg: Sprite2D = $CanvasLayer/transitionBG
@onready var picktxt: Label = $CanvasLayer/pick

var iDay : int = 0
var cards:Array[CardInst]
var tween: Tween 
var select : Array[CardInst] = []

func newDay(_day:int, _cards:Array[CardInst] = []):
	if tween and (tween.is_running()):
		tween.kill()
	iDay = _day
	var check = 3 if iDay == 1 or iDay == 7 else 2
	picktxt.text = "Add " + str(check) + " cards to play\nby RightClick or Store it"
	day.text = "DAY " + str(_day)
	cards = _cards
	picktxt.modulate = Color(0.0, 0.0, 0.0, 0.0)
	transition_bg.modulate = Color(0.0, 0.0, 0.0, 0.0)
	await on(black_bg, 0.1).finished
	await get_tree().create_timer(0.2).timeout
	await on(day, 0.4).finished
	timer.start(1)

func on(node:Node, time:float = 0.8):
	tween = create_tween()
	tween.tween_property(node, "modulate", Color(1.0, 1.0, 1.0, 1.0), time)
	return tween

func off(node:Node, time:float = 0.8):
	tween = create_tween()
	tween.tween_property(node, "modulate", Color(0.0, 0.0, 0.0, 0.0), time)
	return tween

func addCard(card: CardInst):
	selectedBoard.addCard(card)
	sview.updataBoard(selectedBoard)
	
func _on_timer_timeout() -> void:
	await off(day).finished
	picktxt.modulate = Color("ffffffff")
	transition_bg.modulate = Color("000000")
	if !cards.is_empty():
		for c in cards:
			addCard(c)
		await off(transition_bg).finished
	else:
		picktxt.modulate = Color("ffffff00")
		transition_bg.modulate = Color(0.0, 0.0, 0.0, 0.0)
		var temp:Array[CardInst] = []
		selected.emit(temp)
		select.clear()

func offAfterSelect():
	await on(transition_bg).finished
	for c in select:
		selectedBoard.removeCard(c)
	sview.updataBoard(selectedBoard)
	select.clear()
	picktxt.modulate = Color("ffffff00")
	transition_bg.modulate = Color(0.0, 0.0, 0.0, 0.0)
	await off(black_bg).finished

func selectCard(card:CardInst, check:int = 2):
	select.append(card)
	if iDay == 1 or iDay == 7:
		check = 3
	if select.size() == check:
		selected.emit(select.duplicate())
		select.clear()

func _on_sview_string(view: cardView) -> void:
	selectCard(view.card)
	selectedBoard.removeCard(view.card)
	sview.updataBoard(selectedBoard)
