extends Node

@onready var player: AudioStreamPlayer = AudioStreamPlayer.new()
var stream : Array[AudioStreamMP3] = []
var count = 0

func _ready() -> void:
	add_child(player)
	player.finished.connect(_fin)
	var jazz1 := load("res://sound/music/jazz1.mp3") as AudioStreamMP3
	var jazz2 := load("res://sound/music/jazz2.mp3") as AudioStreamMP3
	var jazz3 := load("res://sound/music/jazz3.mp3") as AudioStreamMP3
	var jazz4 := load("res://sound/music/jazz4.mp3") as AudioStreamMP3
	stream = [jazz1, jazz2, jazz3, jazz4]
	player.stream = stream[count]
	player.play()

func _fin():
	count += 1
	if count == stream.size():
		count = 0
	player.stream = stream[count]
	await get_tree().create_timer(randf_range(13,20)).timeout
	player.play()
