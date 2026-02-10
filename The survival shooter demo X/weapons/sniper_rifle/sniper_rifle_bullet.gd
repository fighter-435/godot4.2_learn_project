extends Node3D
var speed=10
func _physics_process(delta):
	$bullet.translate(Vector3(0,speed,0))
	$RayCast3D.target_position=$bullet.position
	if $RayCast3D.is_colliding():
		if $RayCast3D.get_collider().has_method("hit_sniper_rifle"):
			if $bullet.get_global_transform().origin.distance_to($RayCast3D.get_collider().get_global_transform().origin)<7:
				$RayCast3D.get_collider().hit_sniper_rifle()
				$RayCast3D.enabled=false
				$bullet.visible=false
				speed=0
			
