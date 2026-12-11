extends Sprite2D

var light_pos := Vector2(576.0, -300.0)
@onready var titleshadow: Sprite2D = $"../titleshadow"
@onready var shadow_base = titleshadow.position

func _ready() -> void:
	var Loffset = (global_position - light_pos) * 0.03
	titleshadow.position = shadow_base + get_global_transform().basis_xform_inv(Loffset)
