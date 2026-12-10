extends Control
const CARD_VIEW = preload("uid://ba3xcya0kdj1h")
signal cardClick(view:cardView)

func clear():
	for i in get_children():
		i.queue_free()

func _on_click(view:cardView):
	cardClick.emit(view)
	
