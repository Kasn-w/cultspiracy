extends Control
signal cardClick(view)

func clear():
	for i in get_children():
		i.queue_free()

func _on_click(view:cardView):
	cardClick.emit(view)
	
