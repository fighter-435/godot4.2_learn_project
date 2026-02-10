extends Node3D

@onready var magazine=$handle/Magazine
@onready var player=$"../../../.."
@onready var barrel_fire=$Barrel_fire
@onready var shootpoint=$shoot_point
var weapon_name="rifle"
var anim_idle="rifle_idle"
var anim_aiming="rifle_aiming"
var anim_reloading="reloading_rifle"
var anim_put_from_back="put_from_back_rifle"
var shoot_T_rifle=Vector3()
var shoot_bool=false
var timer=0
var fire_timer=0.1

var ammos=600
var mag=30
var mag_main=30
func fire():
	if mag>0:
		if shoot_bool:
			mag-=1
			var b=preload("res://weapons/rifle/rifle_bullet.tscn")
			var bullet=b.instantiate()
			bullet.transform=shootpoint.get_global_transform()
			player.root_node.add_child(bullet)
			timer=0
		
			barrel_fire.visible=true
			await (get_tree().create_timer(0.05).timeout)
			barrel_fire.visible=false
func reloading_off():
	magazine.visible=false
func reloading_on():
	magazine.visible=true

func ammo_reload():
	if ammos>=(mag_main-mag):
		ammos=ammos-(mag_main-mag)
		mag+=mag_main-mag
	else:
		mag+=ammos
		ammos=0
		

func _process(delta):
	timer+=delta
	if timer>=fire_timer:
		shoot_bool=true
	else:
		shoot_bool=false
	shoot_T_rifle=player.shoot_T_point
	if shoot_T_rifle==Vector3(0,0,0):
		shootpoint.look_at(player.shoot_target.get_global_transform().origin,Vector3.UP,true)
	else:
		shootpoint.look_at(shoot_T_rifle,Vector3.UP,true)
	
