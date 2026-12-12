extends Control
signal selected(_selected:Array[CardInst], _sel:bool)

@onready var black_bg: Sprite2D = $CanvasLayer/blackBG
@onready var day: Label = $CanvasLayer/day
@onready var timer: Timer = $Timer

@onready var sview: Control = $CanvasLayer/Sview
@onready var fall_view: Control = $CanvasLayer/fallView

@onready var selectedBoard:Board = Board.new()
@onready var fallBoard:Board = Board.new()
@onready var transition_bg: Sprite2D = $CanvasLayer/transitionBG
@onready var picktxt: Label = $CanvasLayer/pick
@onready var done_bt: Button = $CanvasLayer/doneBT

var iDay : int = 0
var cards:Array[CardInst]
var tween: Tween 
var select : Array[CardInst] = []
var sel := false
var protect := 0

func newDay(_day:int, _cards:Array[CardInst] = []):
	if tween and (tween.is_running()):
		tween.kill()
	toggle_selected(true)
	iDay = _day
	var check = 3 if iDay == 1 or iDay == 7 else 2
	picktxt.text = "Add " + str(check) + " cards to play\nby RightClick or Store it"
	day.text = "DAY " + str(_day)
	cards = _cards
	done_bt.modulate = Color(0.0, 0.0, 0.0, 0.0)
	picktxt.modulate = Color(0.0, 0.0, 0.0, 0.0)
	transition_bg.modulate = Color(0.0, 0.0, 0.0, 0.0)
	await on(black_bg, 0.1).finished
	Sound.play("bell", randf_range(0.8,1.1))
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
		selected.emit(temp, sel)
		#select.clear()

func onBlackScreen():
	done_bt.modulate = Color(0.0, 0.0, 0.0, 0.0)
	picktxt.modulate = Color(0.0, 0.0, 0.0, 0.0)
	transition_bg.modulate = Color(0.0, 0.0, 0.0, 0.0)
	await on(black_bg, 0.5).finished
	transition_bg.modulate = Color(0.0, 0.0, 0.0, 1.0)
	return get_tree().create_timer(0.2).timeout

func offAfterSelect():
	await on(transition_bg).finished
	resetBoard()
	select.clear()
	done_bt.modulate = Color(0.0, 0.0, 0.0, 0.0)
	picktxt.modulate = Color("ffffff00")
	transition_bg.modulate = Color(0.0, 0.0, 0.0, 0.0)
	await off(black_bg).finished

func selectCard(card:CardInst, check:int = 2):
	select.append(card)
	if sel:
		if iDay == 1 or iDay == 7:
			check = 3
		if select.size() == check:
			selected.emit(select.duplicate(), sel)
	else:
		if select.size() == protect:
			selected.emit(select.duplicate(), sel)
		#select.clear()

func _selectCard(view: cardView):
	Sound.play("pickup", randf_range(0.5,0.6))
	if sel:
		selectCard(view.card)
		selectedBoard.removeCard(view.card)
		sview.updataBoard(selectedBoard)
	else:
		selectCard(view.card)
		fallBoard.removeCard(view.card)
		fall_view.updataBoard(fallBoard)

func _on_sview_string(view: cardView) -> void:
	_selectCard(view)

func _on_fall_view_string(view: cardView) -> void:
	_selectCard(view)
	
func endDay(fallen : Array,_protect:= 0):
	toggle_selected(false)
	resetBoard()
	protect = _protect
	picktxt.text = "Protect up to " + str(protect) + " cards from FALL OFF\nby RightClick or Store it"
	picktxt.modulate = Color("ffffffff")
	transition_bg.modulate = Color("000000")
	done_bt.modulate = Color("ffffffff")
	for c in fallen:
		fallBoard.addCard(c)
		fall_view.updataBoard(fallBoard)
	await off(transition_bg).finished

func offAfterSelectFallen():
	await on(transition_bg).finished
	resetBoard()
	select.clear()
	done_bt.modulate = Color(0.0, 0.0, 0.0, 0.0)
	picktxt.modulate = Color("ffffff00")
	transition_bg.modulate = Color(0.0, 0.0, 0.0, 0.0)
	return off(black_bg).finished

func toggle_selected(ch:= false):
	if ch:
		sel = true
		sview.visible = true
		fall_view.visible = false
	else:
		sel = false
		sview.visible = false
		fall_view.visible = true

func resetBoard():
	select.clear()
	selectedBoard = Board.new()
	fallBoard = Board.new()
	sview.updataBoard(selectedBoard)
	fall_view.updataBoard(fallBoard)

func _on_done_bt_pressed() -> void:
	if sel:
		return
	selected.emit(select.duplicate(), sel)
	
