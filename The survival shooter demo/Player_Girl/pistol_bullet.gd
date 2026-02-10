extends Area3D

var bullet_speed=200
var damage=20
func _process(delta):
	translate(Vector3(0,0,-bullet_speed*delta))
	
