extends Node3D
@onready var magazine=$trigger/magazine
@onready var player=$"../../../.."
@onready var barrel_fire=$Barrel_fire
@onready var shootpoint=$shoot_point
var weapon_name="sniper_rifle"
var anim_idle="sniper_idle"
var anim_aiming="sniper_aiming"
var anim_reloading="sniper_rifle_reloading_M"
var anim_reload="sniper_rifle_reload"
var anim_put_from_back="put_from_back_sniper_rifle"
var shoot_bool=true
var fire_timer=0.1
var shoot_T_sniper_rifle=Vector3()

var ammos=30
var mag=5
var mag_main=5
func fire():
	if mag>0:
		if shoot_bool:
			mag-=1
			var b=preload("res://weapons/sniper_rifle/sniper_rifle_bullet.tscn")
			var bullet=b.instantiate()
			bullet.transform=shootpoint.get_global_transform()
			player.root_node.add_child(bullet)
			shoot_bool=false
			barrel_fire.visible=true
			await (get_tree().create_timer(0.05).timeout)
			barrel_fire.visible=false
func reload():
	shoot_bool=true
	
func reloading_off():
	magazine.visible=false
func reloading_on():
	magazine.visible=true
func _process(delta):
	shoot_T_sniper_rifle=player.shoot_T_point
	if shoot_T_sniper_rifle==Vector3(0,0,0):
		shootpoint.look_at(player.shoot_target.get_global_transform().origin,Vector3.UP,true)
	else:
		shootpoint.look_at(shoot_T_sniper_rifle,Vector3.UP,true)
func ammo_reload():
	if ammos>=(mag_main-mag):
		ammos=ammos-(mag_main-mag)
		mag+=mag_main-mag
	else:
		mag+=ammos
		ammos=0
		
