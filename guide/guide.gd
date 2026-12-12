extends Control
@onready var thing: AnimatedSprite2D = $CanvasLayer/thing
@onready var next_bt: Button = $CanvasLayer/nextBT
@onready var prev_bt: Button = $CanvasLayer/prevBT
@onready var canvas_layer: CanvasLayer = $CanvasLayer



func _on_next_bt_pressed() -> void:
	Sound.rplay("buttonlow")
	thing.frame += 1


func _on_prev_bt_pressed() -> void:
	Sound.rplay("buttonlow")
	thing.frame -= 1


func _on_thing_frame_changed() -> void:
	next_bt.visible = true
	prev_bt.visible = true
	if thing.frame == 6:
		next_bt.visible = false
	elif thing.frame == 0:
		prev_bt.visible = false

func toggle():
	if canvas_layer.visible:
		canvas_layer.visible = false
	else:
		canvas_layer.visible = true
		
func on():
	canvas_layer.visible = true

func off():
	canvas_layer.visible = false

func _on_off_pressed() -> void:
	Sound.rplay("buttonlow")
	off()
	
func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		off()
