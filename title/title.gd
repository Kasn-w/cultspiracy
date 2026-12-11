extends Control
@onready var transition_bg: Sprite2D = $CanvasLayer/transitionBG

func _ready() -> void:
	var tween = create_tween()
	tween.tween_property(transition_bg, "modulate", Color(0.0, 0.0, 0.0, 0.0), 1.3)
	await tween.finished
