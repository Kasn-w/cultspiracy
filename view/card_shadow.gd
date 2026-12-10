extends Sprite2D

var light_pos := Vector2(613.0, -337.0)

func _process(delta: float) -> void:
	global_position = (global_position - light_pos).normalized() * 8
