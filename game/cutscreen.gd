extends Control

@onready var black_bg: Sprite2D = $CanvasLayer/blackBG
@onready var day: Label = $CanvasLayer/day
@onready var timer: Timer = $Timer

var cards:Array[CardInst]
var tween: Tween 

func newDay(_day:int, _cards:Array[CardInst] = []):
	if tween and (tween.is_running()):
		tween.kill()
	day.text = "DAY " + str(_day)
	if _cards.size() > 0:
		cards = _cards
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

func _on_timer_timeout() -> void:
	tween = create_tween()
	tween.tween_property(day, "modulate", Color(0.0, 0.0, 0.0, 0.0), 0.8)
	await tween.finished
	if !cards.is_empty():
		off(black_bg, 0.8)
	else:
		off(black_bg, 0.8)
