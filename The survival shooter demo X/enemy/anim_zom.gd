extends CharacterBody3D
var root_node=null
var health=100
var SPEED = 10
var target=Vector3()
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var ins_area=null
var die_timer=0
@onready var agent=$NavigationAgent3D
@onready var get_enemy_node=$get_enemy
@onready var attack_node=$Node3D/eat
@onready var body_model=$Node3D
@onready var anim_tree=$Node3D/AnimationPlayer/AnimationTree
func _physics_process(delta):
	if health>0:
		anim_tree["parameters/Transition/transition_request"]="alive"
	else:
		die_timer+=delta
		anim_tree["parameters/Transition/transition_request"]="dead"
		set_collision_layer_value(4,false)
		set_collision_layer_value(7,true)
		if ins_area!=null:
			ins_area.zom_ctrl=false
			ins_area=null
		
	if root_node.current_sky_states!="night":
		health=0
	
	if die_timer>=10:
		queue_free()
	
	if root_node.player_dead:
		anim_tree["parameters/run/blend_amount"]=(Vector2(anim_tree["parameters/run/blend_amount"],0).lerp(Vector2(0,0),0.3)).x
	if health>0:
		if anim_tree["parameters/attack/active"]==false:
			if get_enemy_node.has_overlapping_bodies():
				if !(attack_node.has_overlapping_bodies()):
					if get_enemy_node.get_overlapping_bodies()[0].protect_bool==false:
						if get_enemy_node.get_overlapping_bodies()[0].dying_bool==false:
							target=get_enemy_node.get_overlapping_bodies()[0].get_global_transform().origin
							agent.target_position=target
							if agent.is_navigation_finished():
								return
							var current_agent_position=self.global_position
							var next_path_position=agent.get_next_path_position()
							var new_vel=next_path_position-current_agent_position
							new_vel=new_vel.normalized()
							new_vel=new_vel*SPEED
							velocity=new_vel
							move_and_slide()
							anim_tree["parameters/run/blend_amount"]=(Vector2(anim_tree["parameters/run/blend_amount"],0).lerp(Vector2(1,0),0.3)).x
							$rig.look_at(next_path_position,Vector3.UP,true)
							#body_model.rotation_degrees.y=$rig.rotation_degrees.y
							body_model.rotation_degrees.y=body_model.rotation_degrees.lerp($rig.rotation_degrees,0.3).y
						else:
							anim_tree["parameters/run/blend_amount"]=(Vector2(anim_tree["parameters/run/blend_amount"],0).lerp(Vector2(0,0),0.3)).x
					else:
						anim_tree["parameters/run/blend_amount"]=(Vector2(anim_tree["parameters/run/blend_amount"],0).lerp(Vector2(0,0),0.3)).x
						if not is_on_floor():
							velocity.y -= gravity * delta
							move_and_slide()
	else:
			anim_tree["parameters/run/blend_amount"]=(Vector2(anim_tree["parameters/run/blend_amount"],0).lerp(Vector2(0,0),0.3)).x
			if not is_on_floor():
				velocity.y -= gravity * delta
				move_and_slide()
	if attack_node.has_overlapping_bodies():
		if anim_tree["parameters/attack/active"]==false:
			anim_tree["parameters/attack/request"]=1
		anim_tree["parameters/run/blend_amount"]=(Vector2(anim_tree["parameters/run/blend_amount"],0).lerp(Vector2(0,0),0.3)).x
	
	
func anim_attack():
	if attack_node.has_overlapping_bodies():
		attack_node.get_overlapping_bodies()[0].hit()

func hit_rifle():
	health-=25
func hit_sniper_rifle():
	health-=100
func hit_knife():
	health-=100
