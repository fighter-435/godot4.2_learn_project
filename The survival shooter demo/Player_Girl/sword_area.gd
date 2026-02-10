extends Area3D

var damage=50

func hit():
	if get_overlapping_bodies().size()>=1:
		get_overlapping_bodies()[0].lose_health()
