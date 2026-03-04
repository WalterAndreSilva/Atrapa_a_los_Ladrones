extends Node


var hoverGota = AudioStreamPlayer.new()

func _ready():
	self.add_child(hoverGota)
	hoverGota.stream = load("res://sound/gota.wav")

func play_hoverGota():
	hoverGota.play()
