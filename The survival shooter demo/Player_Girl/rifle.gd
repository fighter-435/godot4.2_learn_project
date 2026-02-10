extends Node3D

@onready var player=$"../../../.."
var ammo=150
var magazine=30
var main_m=30
var automatic=true
@onready var shootpoint=$rifle/Shoot_Point_Rifle
func Fire_Weapon():
	magazine=magazine-1
	
	var b=preload("res://Player_Girl/rifle_bullet.tscn")
	var bullet=b.instantiate()
	#bullet.position=shootpoint.get_global_position()
	#bullet.rotation=shootpoint.get_global_rotation()
	bullet.transform=shootpoint.get_global_transform()
	player.main_node.add_child(bullet)
	
	$rifle/rifle_fire.visible=true
	await get_tree().create_timer(0.1).timeout
	$rifle/rifle_fire.visible=false
	
func reload():
	if ammo>=(main_m-magazine):
		ammo=ammo-(main_m-magazine)
		magazine+=main_m-magazine
	else:
		ammo=0
		magazine+=main_m-magazine

