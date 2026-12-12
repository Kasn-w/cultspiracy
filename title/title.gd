extends Control
@onready var transition_bg: Sprite2D = $CanvasLayer/transitionBG
@onready var guide: Control = $Guide

var board: Board
var pool: cardPool
var positionArr := [Vector2(318,254),
					Vector2(172,399),
					Vector2(357,502),
					Vector2(546,433),
					Vector2(579,276)
					]
@onready var view: Control = $view
@onready var string: Control = $string

func _ready() -> void:
	guide.off()
	board = Board.new()
	board.budget = 20
	pool = cardPool.new()
	var drawCard = pool.drawRandom(5)
	var drawInst : Array[CardInst] = []
	for defPath in drawCard:
		drawInst.append(CardInst.new(defPath))
		
	var count := 0
	for c in drawInst:
		board.addCard(c)
		view.addCardPosition(c, positionArr[count])
		count += 1
	
	randomString()
	var tween = create_tween()
	tween.tween_property(transition_bg, "modulate", Color(0.0, 0.0, 0.0, 0.0), 0.8)
	await tween.finished

func randomString():
	for c in board.card:
		for i in range(randi_range(1,3)):
			var temp : CardInst = board.card.filter(func(card): return card != c).pick_random()
			board.addString([c, temp])
	view.updataBoard(board)
	string.label_off()


func _on_start_pressed() -> void:
	Sound.play("button")
	var tween = create_tween()
	tween.tween_property(transition_bg, "modulate", Color(0.0, 0.0, 0.0, 1.0), 0.8)
	await tween.finished
	get_tree().change_scene_to_file("res://transition/intro.tscn")


func _on_guide_pressed() -> void:
	Sound.rplay("button")
	guide.toggle()
