extends Control
signal destroy(me)
const STRING_VIEW = preload("uid://b4ldw3x1dgmn")

func clear():
	for i in get_children():
		i.queue_free()
	
func addString(view:Array[cardView], score):
	var nString = STRING_VIEW.instantiate()
	add_child(nString)
	nString.setup(view, score)
	nString.destroy.connect(_on_destroy)

func label_off():
	for i in get_children():
		i.label_off()

func _on_destroy(line:Line2D):
	destroy.emit(line)
