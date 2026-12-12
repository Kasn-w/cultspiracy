extends Node

var sfx := {
	"bell": preload("res://sound/sfx/bell.mp3"),
	"button": preload("res://sound/sfx/button.mp3"),
	"buttonlow": preload("res://sound/sfx/buttonLower.mp3"),
	"guide": preload("res://sound/sfx/guide.mp3"),
	"lightflicker": preload("res://sound/sfx/lightFlicker.mp3"),
	"pickup": preload("res://sound/sfx/pickup.mp3"),
	"pin": preload("res://sound/sfx/pin.mp3"),
	"speakerclack": preload("res://sound/sfx/speakerClack.mp3"),
	"storage": preload("res://sound/sfx/storage.mp3"),
	"error": preload("res://sound/sfx/error.mp3"),
	"buttonmid" : preload("res://sound/sfx/buttonmid.mp3"),
}

func play(name: String, pitch := 1.0) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = sfx[name]
	p.pitch_scale = pitch
	p.bus = "SFX"
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
	
func rplay(name: String) -> void:
	var p := AudioStreamPlayer.new()
	p.stream = sfx[name]
	p.pitch_scale = randf_range(0.8,1.2)
	p.bus = "SFX"
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
