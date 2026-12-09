class_name stringView extends Line2D
@onready var score: Label = $score

var point: Array[cardView]

func _ready() -> void:
	set_process(false)

func setup(view:Array[cardView], _score):
	point = view
	score.text = str(_score)
	set_process(true)
	
func _process(delta: float) -> void:
	points = PackedVector2Array([point[0].global_position, point[1].global_position])
	update_label()

func update_label() -> void:
	if get_point_count() < 2:
		return
	score.reset_size()
	var mid := (get_point_position(0) + get_point_position(get_point_count() - 1)) / 2.0
	score.position = mid - (score.size / 2.0)
