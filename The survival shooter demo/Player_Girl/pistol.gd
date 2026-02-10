extends Node3D

@onready var player=$"../../../.."
var ammo=100
var magazine=15
var main_m=15
var automatic=false
@onready var shootpoint=$pistol/Shoot_Point_pistol
func Fire_Weapon():
	magazine=magazine-1
	
	var b=preload("res://Player_Girl/pistol_bullet.tscn")
	var bullet=b.instantiate()
	#bullet.position=shootpoint.get_global_position()
	#bullet.rotation=shootpoint.get_global_rotation()
	bullet.transform=shootpoint.get_global_transform()
	player.main_node.add_child(bullet)
	
	$pistol/pistol_fire.visible=true
	await get_tree().create_timer(0.1).timeout
	$pistol/pistol_fire.visible=false

func reload():
	if ammo>=(main_m-magazine):
		ammo=ammo-(main_m-magazine)
		magazine+=main_m-magazine
	else:
		ammo=0
		magazine+=main_m-magazine
