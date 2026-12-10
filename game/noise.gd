extends Sprite2D

func _process(delta: float) -> void:
	region_rect.position.x += delta * 5
	region_rect.position.y += delta * 5
