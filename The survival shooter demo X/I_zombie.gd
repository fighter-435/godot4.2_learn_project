extends Area3D


var zom_ctrl=false
var root_node=null
var ins_timer=0
func _physics_process(delta):
	ins_timer+=delta
	if root_node!=null:
		if root_node.current_sky_states=="night":
			if zom_ctrl==false:
				if self.has_overlapping_bodies()==false:
					if ins_timer>=10:
						var zombie_main=preload("res://enemy/anim_zom.tscn")
						var zombie=zombie_main.instantiate()
						zombie.transform=self.get_global_transform()
						zombie.ins_area=self
						zombie.root_node=root_node
						root_node.add_child(zombie)
						zom_ctrl=true
						ins_timer=0
	
