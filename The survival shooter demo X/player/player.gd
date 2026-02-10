extends CharacterBody3D
@onready var get_shield_node=$get_shield
@onready var root_node=$".."
@onready var shoot_target=$rot_X/rot_Y/SpringArm3D/Camera3D/shoot_target
var SPEED = 20
const JUMP_VELOCITY = 70
var vel=Vector3()
# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
@onready var alert_shield_node=$alert_shield
@onready var rotX=$rot_X
@onready var rotY=$rot_X/rot_Y
@onready var anim_tree_node=$AnimationPlayer/AnimationTree
@onready var knife_model=$Armature/Skeleton3D/right_hand/knife
@onready var ammos_ui=$ammos
@onready var health_ui=$health_control/health_ui/Node2D1/Node2D2
@onready var hunger_ui=$health_control/hunger_ui/Node2D1/Node2D2
@onready var get_object_ray=$rot_X/rot_Y/SpringArm3D/Camera3D/get_object
@onready var get_object_ui=$get_object_ui
@onready var shoot_T_node=$rot_X/rot_Y/SpringArm3D/Camera3D/shoot_T
@onready var sky_states_text_node=$sky_states_text
var state_machine_arm=null
var weapons=[]
var using_weapon=null
var weapon_id=0
var aiming=false
var shoot_T_point=Vector3()
var health=100
var hunger=100
var H_lost_timer=0
var H_timer=1
var protect_bool=false
var days_player=0
@onready var audio_run=$run
func _ready():
	state_machine_arm=anim_tree_node["parameters/arm_anim/playback"]
	weapons.append($Armature/Skeleton3D/right_hand/rifle)
	weapons.append($Armature/Skeleton3D/right_hand/sniper_rifle)#0:rifle 1:sniper_rifle
	using_weapon=weapons[0]
	state_machine_arm.start(using_weapon.anim_idle)
	audio_run.volume_db=-80
func _physics_process(delta):
	if Kvec!=Vector2(0,0):
		audio_run.volume_db=0
	else:
		audio_run.volume_db=-80
	days_player=root_node.days
	$days.text="days"+str(days_player)
	if Input.is_action_just_pressed("quit"):
		root_node.quit_to_menu()
	sky_states_text_node.text=root_node.current_sky_states
	alert_shield_node.visible=protect_bool
	dead()
	if shoot_T_node.is_colliding():
		shoot_T_point=shoot_T_node.get_collision_point()
	floor_snap_length=20
	var vel_z=Vector3()
	var vel_x=Vector3()
	vel_z=Kvec.y*(rotX.get_global_transform().basis.z.normalized())
	vel_x=-Kvec.x*(rotX.get_global_transform().basis.x.normalized())
	vel=(vel_z+vel_x).normalized()*SPEED
	velocity.x=vel.x
	velocity.z=vel.z
	if anim_tree_node["parameters/attack/active"]==true:
		SPEED=0
	else:
		SPEED=20
	if dying_bool==false:
		Player_Input()
	protecting()
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta
		anim_tree_node["parameters/jump_loop/blend_amount"]=Vector2(anim_tree_node["parameters/jump_loop/blend_amount"],0).lerp(Vector2(1,0),0.3).x
		SPEED=Vector2(SPEED,0).lerp(Vector2(0,0),0.01).x
	else:
		anim_tree_node["parameters/jump_loop/blend_amount"]=Vector2(anim_tree_node["parameters/jump_loop/blend_amount"],0).lerp(Vector2(0,0),0.3).x
		SPEED=Vector2(SPEED,0).lerp(Vector2(20,0),0.01).x
	# Handle jump.
	if dying_bool==false:
		if Input.is_action_just_pressed("space") and is_on_floor():
			if anim_tree_node["parameters/attack/active"]==false:
				velocity.y = JUMP_VELOCITY
	if anim_tree_node["parameters/attack/active"]==false:
		if (Kvec.x!=0||Kvec.y!=0)&&dying_bool==false:
			$Armature.transform=$Armature.transform.interpolate_with($rot_X.transform,0.3)
		if aiming&&dying_bool==false:
			$Armature.transform=$Armature.transform.interpolate_with($rot_X.transform,0.3)#-7.176 to -3.886
			$rot_X/rot_Y/SpringArm3D/Camera3D.position.z=Vector2($rot_X/rot_Y/SpringArm3D/Camera3D.position.z,0).lerp(Vector2(-3.886,0),0.3).x
			$rot_X/rot_Y/SpringArm3D.spring_length=Vector2($rot_X/rot_Y/SpringArm3D.spring_length,0).lerp(Vector2(-3.855,0),0.3).x
		else:
			$rot_X/rot_Y/SpringArm3D/Camera3D.position.z=Vector2($rot_X/rot_Y/SpringArm3D/Camera3D.position.z,0).lerp(Vector2(-7.176,0),0.3).x
			$rot_X/rot_Y/SpringArm3D.spring_length=Vector2($rot_X/rot_Y/SpringArm3D.spring_length,0).lerp(Vector2(-7.185,0),0.3).x
	else:
		$rot_X/rot_Y/SpringArm3D/Camera3D.position.z=Vector2($rot_X/rot_Y/SpringArm3D/Camera3D.position.z,0).lerp(Vector2(-7.176,0),0.3).x
		$rot_X/rot_Y/SpringArm3D.spring_length=Vector2($rot_X/rot_Y/SpringArm3D.spring_length,0).lerp(Vector2(-7.185,0),0.3).x
	if dying_bool==false:
		$fire_ui_c.visible=aiming
	move_and_slide()
	if anim_tree_node["parameters/attack/active"]==false:
		anim_tree_node["parameters/run/blend_position"]=anim_tree_node["parameters/run/blend_position"].lerp(Kvec,0.3)
	weapons_control()
	ui_control()
	get_object()
var Kup=0
var Kdown=0
var Kleft=0
var Kright=0
var Kvec=Vector2()

var idle_up=0
var idle_right=0
var aiming_up=0
var aiming_right=0
func Player_Input():
	if Input.is_action_pressed("forward"):
		Kup=1
	else :
		Kup=0
	if Input.is_action_pressed("back"):
		Kdown=1
	else :
		Kdown=0
	if Input.is_action_pressed("right"):
		Kright=1
	else :
		Kright=0
	if Input.is_action_pressed("left"):
		Kleft=1
	else :
		Kleft=0
	Kvec=Vector2(Kright-Kleft,Kup-Kdown)
	
	if is_on_floor():
		if Kvec.y>0:
			if Kvec.x==0:
				idle_up=0.36
				idle_right=0.2
				aiming_up=0.44
				aiming_right=0.25
			if Kvec.x<0:
				idle_up=-0.35
				idle_right=0.74
				aiming_up=0.14
				aiming_right=0.74
			if Kvec.x>0:
				idle_up=0.17
				idle_right=0.17
				aiming_up=0.14
				aiming_right=0.09
		if Kvec.y<0:
			if Kvec.x==0:
				idle_up=0.01
				idle_right=0.35
				aiming_up=-0.06
				aiming_right=0.4
			if Kvec.x>0:
				idle_up=-0.16
				idle_right=0.88
				aiming_up=0.14
				aiming_right=0.89
			if Kvec.x<0:
				idle_up=-0.16 
				idle_right=0
				aiming_up=0.04
				aiming_right=-0.11
		if Kvec.y==0:
			if Kvec.x<0:
				idle_up=0.06
				idle_right=-0.01
				aiming_up=0.14
				aiming_right=0
			if Kvec.x>0:
				idle_up=0.06
				idle_right=-0.21
				aiming_up=0.14
				aiming_right=-0.25
			if Kvec.x==0:
				idle_right=0
				aiming_right=0
			idle_up=0
			aiming_up=0
	else:
		idle_up=0
		aiming_up=0
		idle_right=0
		aiming_right=0
func weapons_control():
	if Input.is_action_just_pressed("switch"):
		if anim_tree_node["parameters/attack/active"]==false:
			if state_machine_arm.get_current_node()==using_weapon.anim_idle:
				if weapon_id==0:
					weapon_id=1
				elif weapon_id==1:
					weapon_id=0
	using_weapon=weapons[weapon_id]
	state_machine_arm.travel(using_weapon.anim_idle)
	if Input.is_action_pressed("fire")&&dying_bool==false:
		if protect_bool==false:
			if anim_tree_node["parameters/attack/active"]==false:
				if (state_machine_arm.get_current_node()==using_weapon.anim_aiming):
					using_weapon.fire()
	if anim_tree_node["parameters/attack/active"]==false:
		if Input.is_action_pressed("aiming")&&dying_bool==false:
			if anim_tree_node["parameters/attack/active"]==false:
				if using_weapon.weapon_name=="sniper_rifle":
					$rot_X/rot_Y/SpringArm3D/Camera3D.current=false
					$rot_X/rot_Y/Camera_sniper.current=true
				else:
					$rot_X/rot_Y/SpringArm3D/Camera3D.current=true
					$rot_X/rot_Y/Camera_sniper.current=false
			if (state_machine_arm.get_current_node()==using_weapon.anim_idle):
				state_machine_arm.travel(using_weapon.anim_aiming)
				aiming=true
			elif  (state_machine_arm.get_current_node()==using_weapon.anim_aiming):
				state_machine_arm.travel(using_weapon.anim_aiming)
				aiming=true
		else :
			state_machine_arm.travel(using_weapon.anim_idle)
			aiming=false
			$rot_X/rot_Y/SpringArm3D/Camera3D.current=true
			$rot_X/rot_Y/Camera_sniper.current=false
	if Input.is_action_just_pressed("reloading"):
		if anim_tree_node["parameters/attack/active"]==false:
			if (state_machine_arm.get_current_node()==using_weapon.anim_idle)||(state_machine_arm.get_current_node()==using_weapon.anim_aiming):
				if (using_weapon.mag<using_weapon.mag_main)&&using_weapon.ammos>0:
					state_machine_arm.travel(using_weapon.anim_reloading)
			
			
			
	if using_weapon.weapon_name=="sniper_rifle":
		if anim_tree_node["parameters/attack/active"]==false:
			if using_weapon.shoot_bool==false:
				if (state_machine_arm.get_current_node()==using_weapon.anim_idle)||(state_machine_arm.get_current_node()==using_weapon.anim_aiming):
						state_machine_arm.travel(using_weapon.anim_reload)
	
	#rifle_idle
	anim_tree_node["parameters/arm_anim/rifle_idle/X/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/rifle_idle/X/blend_amount"],0).lerp(Vector2(idle_right,0),0.3).x
	anim_tree_node["parameters/arm_anim/rifle_idle/M/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/rifle_idle/M/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+idle_up,0),0.3).x
	anim_tree_node["parameters/arm_anim/rifle_idle/left/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/rifle_idle/left/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+idle_up,0),0.3).x
	anim_tree_node["parameters/arm_anim/rifle_idle/right/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/rifle_idle/right/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+idle_up,0),0.3).x
	#rifle_aiming
	anim_tree_node["parameters/arm_anim/rifle_aiming/X/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/rifle_aiming/X/blend_amount"],0).lerp(Vector2(aiming_right,0),0.3).x
	anim_tree_node["parameters/arm_anim/rifle_aiming/M/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/rifle_aiming/M/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+aiming_up,0),0.3).x
	anim_tree_node["parameters/arm_anim/rifle_aiming/left/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/rifle_aiming/left/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+aiming_up,0),0.3).x
	anim_tree_node["parameters/arm_anim/rifle_aiming/right/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/rifle_aiming/right/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+aiming_up,0),0.3).x
	#sniper_idle
	anim_tree_node["parameters/arm_anim/sniper_idle/X/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/sniper_idle/X/blend_amount"],0).lerp(Vector2(idle_right,0),0.3).x
	anim_tree_node["parameters/arm_anim/sniper_idle/L/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/sniper_idle/L/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+idle_up,0),0.3).x
	anim_tree_node["parameters/arm_anim/sniper_idle/M/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/sniper_idle/M/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+idle_up,0),0.3).x
	anim_tree_node["parameters/arm_anim/sniper_idle/R/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/sniper_idle/R/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+idle_up,0),0.3).x
	#sniper_aiming
	anim_tree_node["parameters/arm_anim/sniper_aiming/X/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/sniper_aiming/X/blend_amount"],0).lerp(Vector2(aiming_right,0),0.3).x
	anim_tree_node["parameters/arm_anim/sniper_aiming/M/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/sniper_aiming/M/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+aiming_up,0),0.3).x
	anim_tree_node["parameters/arm_anim/sniper_aiming/left/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/sniper_aiming/left/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+aiming_up,0),0.3).x
	anim_tree_node["parameters/arm_anim/sniper_aiming/right/blend_amount"]=Vector2(anim_tree_node["parameters/arm_anim/sniper_aiming/right/blend_amount"],0).lerp(Vector2(-$rot_X/rot_Y.rotation_degrees.x/45+aiming_up,0),0.3).x
	
	if protect_bool==false:
		if Input.is_action_just_pressed("knife_attack"):
			if (state_machine_arm.get_current_node()==using_weapon.anim_idle)||(state_machine_arm.get_current_node()==using_weapon.anim_aiming):
				if anim_tree_node["parameters/attack/active"]==false:
					anim_tree_node["parameters/attack/request"]=1
	if anim_tree_node["parameters/attack/active"]==false:
		knife_model.visible=false
		if using_weapon.visible==false:
			state_machine_arm.travel(using_weapon.anim_put_from_back)

var mouse_speed=0.08
func _input(event):
	Input.set_mouse_mode(2)
	if event is InputEventMouseMotion:
		rotX.rotation_degrees.y-=event.relative.x*mouse_speed
		rotY.rotation_degrees.x+=event.relative.y*mouse_speed
		$rot_X/rot_Y.rotation_degrees.x=clamp($rot_X/rot_Y.rotation_degrees.x,-45,45)
		
		
		
func ui_control():
	ammos_ui.text=str(using_weapon.mag)+"/"+str(using_weapon.ammos)
	
	hunger_ui.scale.x=hunger
	health_ui.scale.x=health
	H_lost_timer+=get_physics_process_delta_time()
	if H_lost_timer>=H_timer:
		H_lost_timer=0
		if hunger>0:
			hunger-=0.5
		else:
			if health>=0:
				health-=0.5
	if hunger_ui.scale.x<=0:
		$health_control/hunger_ui/Node2D1/Node2D2/hunger.visible=false
	else:
		$health_control/hunger_ui/Node2D1/Node2D2/hunger.visible=true
	if health_ui.scale.x<=0:
		$health_control/health_ui/Node2D1/Node2D2/health.visible=false
	else:
		$health_control/health_ui/Node2D1/Node2D2/health.visible=true
	hunger=clamp(hunger,0,100)
	health=clamp(health,0,100)
	
	
func get_object():
	if dying_bool==false:
		if Input.is_action_just_pressed("get_object"):
			if get_object_ray.is_colliding():
				if get_object_ray.get_collider().tag=="food":
					if get_object_ray.get_collider().visible==true:
						if hunger+get_object_ray.get_collider().hunger_N<=100:
							get_object_ray.get_collider().eat(self)
				if get_object_ray.get_collider().tag=="medicine_box":
					get_object_ray.get_collider().cure(self)
	
	if get_object_ray.is_colliding():
		get_object_ui.text="Press E"+"-----"+get_object_ray.get_collider().function_text
	else:
		get_object_ui.text=""
var dying_bool=false
@onready var you_dead_text=$"You dead"
func dead():
	if health<=0:
		anim_tree_node["parameters/Transition/transition_request"]="dead"
		dying_bool=true
		set_collision_layer_value(2,false)
		set_collision_layer_value(7,true)
		SPEED=0
		you_dead_text.visible=true
		root_node.player_dead=true
		$fire_ui_c.visible=false
		$rot_X/rot_Y/SpringArm3D/Camera3D.current=true
		$rot_X/rot_Y/Camera_sniper.current=false
func hit():
	health-=20
func protecting():
	if get_shield_node.has_overlapping_areas():
		protect_bool=true
	else:
		protect_bool=false
@onready var knife_attack_anim_node=$knife_attack_range
func knife_attack_anim():
	if knife_attack_anim_node.has_overlapping_bodies():
		knife_attack_anim_node.get_overlapping_bodies()[0].hit_knife()
