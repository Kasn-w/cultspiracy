extends Timer

@onready var light: PointLight2D = $"../PointLight2D"
@onready var view: Control = $"../view"
@onready var store_view: Control = $"../storeView"

func _on_timeout() -> void:
	Sound.rplay("lightflicker")
	for i in randi_range(1,2):
		await fliker(waitTime())
		lightOn(waitTime())
		await get_tree().create_timer(randf_range(0.5, 1)).timeout
	lightOn(waitTime())
	start(randi_range(50,70))

func waitTime():
	return randf_range(0.1, 0.2)

func fliker(wait: float, energy:= 0.8):
	light.energy = 0.8
	view.lightOff()
	store_view.lightOff()
	return get_tree().create_timer(wait).timeout 

func lightOn(wait: float):
	light.energy = 1.4
	view.lightOn()
	store_view.lightOn()
