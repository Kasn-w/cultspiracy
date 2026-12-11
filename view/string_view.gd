class_name stringView extends Line2D
signal destroy(me)
@onready var score: Label = $score

var point: Array[cardView]

func _ready() -> void:
	set_process(false)

func setup(view:Array[cardView], _score):
	point = view
	score.text = str(_score["Score"])
	if (_score["time"] == 2):
		default_color = Color("414141ff")
	set_process(true)
	
func _process(delta: float) -> void:
	points = PackedVector2Array([point[0].global_position, point[1].global_position])
	update_label()

func recheck(_score):
	score.text = str(_score["Score"])

func update_label() -> void:
	if get_point_count() < 2:
		return
	score.reset_size()
	var mid := (get_point_position(0) + get_point_position(get_point_count() - 1)) / 2.0
	score.position = mid - (score.size / 2.0)

func label_off():
	score.visible = false

func _on_area_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			destroy.emit(self)
