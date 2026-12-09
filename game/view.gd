extends Control
const CARD_VIEW = preload("uid://ba3xcya0kdj1h")
signal string(view:cardView)

func _ready() -> void:
	get_viewport().physics_object_picking_sort = true
	get_viewport().physics_object_picking_first_only = true

func addCard(card : CardInst):
	var card_v = CARD_VIEW.instantiate()
	add_child(card_v)
	card_v.click.connect(_on_click)
	card_v.string.connect(_on_string)
	card_v.setup(card)
	card_v.global_position = Vector2(randf_range(300,900), randf_range(200,300))
	card_v.rotation_degrees  = clamp(randfn(0.0, 6.0), -10, 10)
	z_orderCal()

func _on_click(view):
	move_child(view, -1)
	z_orderCal()

func _on_string(view):
	string.emit(view)
	
func z_orderCal():
	var i := 0
	for c in get_children():
		c.z_index = i * 5
		i += 1
