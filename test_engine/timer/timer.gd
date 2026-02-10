extends Node2D

var timer=0
func _process(delta):
	timer+=delta
	print(timer)
	if timer>=10:
		timer=0
