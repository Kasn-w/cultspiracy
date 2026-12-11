extends Control

@export var text : Array[TextEntry] = []
@export var goto := "res://game/game.tscn"

@onready var word: Label = $CanvasLayer/word
var tween : Tween
var count := 0

func _ready() -> void:
	word.modulate = Color(0.0, 0.0, 0.0, 0.0)

func on(node:Node, time:float = 0.8):
	tween = create_tween()
	tween.tween_property(node, "modulate", Color(1.0, 1.0, 1.0, 1.0), time)
	return tween

func off(node:Node, time:float = 0.8):
	tween = create_tween()
	tween.tween_property(node, "modulate", Color(0.0, 0.0, 0.0, 0.0), time)
	return tween
	
func _on_interval_timeout() -> void:
	if count == text.size():
		get_tree().change_scene_to_file(goto)
		return
	word.text = text[count]["text"].replace("\\n", "\n")
	word.label_settings.font_size = text[count]["size"]
	await on(word,0.8).finished
	await get_tree().create_timer(1.8).timeout
	await off(word,0.8).finished
	await get_tree().create_timer(0.3).timeout
	count += 1
	_on_interval_timeout()
	
	
