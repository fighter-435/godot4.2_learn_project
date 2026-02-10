extends CharacterBody3D
@onready var main_node=$".."

const SPEED = 8
const JUMP_VELOCITY = 10
var player_active=true
# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/3d/default_gravity")
var vel_z=Vector3()
var vel_x=Vector3()
var vel=Vector3()

var weapon_id=0
var weapons=["rifle","pistol","sword"]
var weapons_max=2
var weapons_nodes=[null,null,null]
var jump=0
var attack1_bool=false
var attack2_bool=false
var attack3_bool=false
@onready var rot_model=$skeleton

@onready var anim_tree=$AnimationPlayer/AnimationTree
@onready var state_machine = anim_tree["parameters/StateMachine/playback"]
func ui_control():
	$mag_n.text=str(weapons_nodes[weapon_id].magazine)+"/"+str(weapons_nodes[weapon_id].ammo)
func _ready():
	state_machine.start("basic_idle")
	state_machine.travel(weapons[weapon_id]+"_idle")
	weapons_nodes[0]=$skeleton/Skeleton3D/right_hand/rifle
	weapons_nodes[1]=$skeleton/Skeleton3D/right_hand/pistol
	weapons_nodes[2]=$skeleton/Skeleton3D/right_hand/sword

var MLS=Vector2()

func fire_weaopn():
	weapons_nodes[weapon_id].shootpoint.look_at($cam_X/cam_Y/SpringArm3D/Camera3D/camera_forward.get_global_transform().origin)
func animation_control():
	
	anim_tree["parameters/StateMachine/pistol_idle/Blend3/blend_amount"]=$cam_X/cam_Y.rotation_degrees.x/70
	anim_tree["parameters/StateMachine/rifle_idle/Blend3/blend_amount"]=$cam_X/cam_Y.rotation_degrees.x/70
	#print(state_machine.get_current_play_position())
	if Input.is_action_just_pressed("player_action")&&state_machine.get_current_node()==weapons[weapon_id]+"_idle":
		if weapon_id<weapons_max:
			weapon_id+=1
		else:
			weapon_id=0
		state_machine.travel(weapons[weapon_id]+"_idle")
	var move_vec=Vector2(Dright,Dup)
	anim_tree["parameters/Moving/blend_position"]=anim_tree["parameters/Moving/blend_position"].lerp(move_vec,0.3)
	anim_tree["parameters/jump/blend_amount"]=(Vector2(anim_tree["parameters/jump/blend_amount"],0).lerp(Vector2(jump,0),0.3)).x
	if !(is_on_floor()):
		jump=1
	else:
		jump=0
	
	#MLS=MLS.lerp(Vector2(ML,ML),0.5)
	if Input.is_action_pressed("aiming"):
		if Input.is_action_pressed("fire"):
			if anim_tree["parameters/StateMachine/rifle_idle/OneShot/active"]==false&&weapons_nodes[weapon_id].magazine>0:
				anim_tree["parameters/StateMachine/rifle_idle/OneShot/request"]=AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		if Input.is_action_just_pressed("fire"):
			if anim_tree["parameters/StateMachine/pistol_idle/OneShot/active"]==false&&weapons_nodes[weapon_id].magazine>0:
				anim_tree["parameters/StateMachine/pistol_idle/OneShot/request"]=AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
	if Input.is_action_just_pressed("reload"):
		if weapons_nodes[weapon_id].magazine<weapons_nodes[weapon_id].main_m&&weapons_nodes[weapon_id].ammo!=0:
			if state_machine.get_current_node()!=weapons[weapon_id]+"reload":
				state_machine.travel(weapons[weapon_id]+"_reload")
#var timer1=0
#var timer2=0
#var timer3=0
#var sword_attack_n=0
#func sword_attack():

#	print(sword_attack_n)
#	if anim_tree["parameters/sword_act_1/active"]:
#		timer1+=get_process_delta_time()
#		print(timer1)
#	else:
#		timer1=0
#	if anim_tree["parameters/sword_act_2/active"]:
#		timer2+=get_process_delta_time()
#		print(timer2)
#	else:
#		timer2=0
#	if anim_tree["parameters/sword_act_3/active"]:
#		timer3+=get_process_delta_time()
#		print(timer3)
#	else:
#		timer3=0
#	if sword_attack_n==1:
#		if anim_tree["parameters/sword_act_1/active"]==false:
#			sword_attack_n=0
#	if sword_attack_n==2:
#		if anim_tree["parameters/sword_act_2/active"]==false:
#			sword_attack_n=0
#	if sword_attack_n==3:
#		if anim_tree["parameters/sword_act_3/active"]==false:
#			sword_attack_n=0
#	if Input.is_action_pressed("fire"):
#		if state_machine.get_current_node()=="sword_idle":
#			if anim_tree["parameters/sword_act_1/active"]==false:
#					if sword_attack_n==0:
#						anim_tree["parameters/sword_act_1/request"]=AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
#						sword_attack_n=1
#						return
#			if sword_attack_n==1:
#				if anim_tree["parameters/sword_act_2/active"]==false:
#					if timer1>=0.55&&timer1<=0.65:
#						anim_tree["parameters/sword_act_2/request"]=AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
#						sword_attack_n=2
#						return
		#	if sword_attack_n==2:
		#		if anim_tree["parameters/sword_act_3/active"]==false:
		#			if timer2>=0.5&&timer2<=0.65:
		#				anim_tree["parameters/sword_act_3/request"]=AnimationNodeOneShot.ONE_SHOT_REQUEST_FIRE
		#				sword_attack_n=3
		#				return
func _physics_process(delta):
	ui_control()
	#sword_attack()
	fire_weaopn()
	animation_control()
	player_input()
	# Add the gravity.
	if not is_on_floor():
		velocity.y -= gravity * delta
	vel_z=Dup*($cam_X.get_global_transform().basis.z.normalized())
	vel_x=-Dright*($cam_X.get_global_transform().basis.x.normalized())
	vel=(vel_z+vel_x).normalized()*SPEED
	velocity.x=vel.x
	velocity.z=vel.z
	if Dup!=0||Dright!=0:
		rot_model.transform=rot_model.transform.interpolate_with($cam_X.transform,0.3)
	
	# Handle jump.
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = JUMP_VELOCITY
	move_and_slide()
	if state_machine.get_current_node()!="sword_idle":
		if Input.is_action_pressed("aiming"):
			rot_model.transform=rot_model.transform.interpolate_with($cam_X.transform,0.3)
		$aim.visible=Input.is_action_pressed("aiming")
	
var mouse_speed=0.08
func _input(event):
	Input.set_mouse_mode(2)
	if player_active:
		if event is InputEventMouseMotion:
			$cam_X.rotation_degrees.y-=event.relative.x*mouse_speed
			$cam_X/cam_Y.rotation_degrees.x+=event.relative.y*mouse_speed
			$cam_X/cam_Y.rotation_degrees.x=clamp($cam_X/cam_Y.rotation_degrees.x,-70,70)

var Kup=0
var Kdown=0
var Kleft=0
var Kright=0
var Dup=0
var Dright=0
var ML=0
func player_input():
	if Input.is_action_pressed("forward"):
		Kup=1
	else:
		Kup=0
	if Input.is_action_pressed("back"):
		Kdown=1
	else:
		Kdown=0
	if Input.is_action_pressed("left"):
		Kleft=1
	else:
		Kleft=0
	if Input.is_action_pressed("right"):
		Kright=1
	else:
		Kright=0
	Dup=Kup-Kdown
	Dright=Kright-Kleft
	if Input.is_action_pressed("fire"):
		ML=1
	else:
		ML=0
