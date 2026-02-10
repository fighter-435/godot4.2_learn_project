extends Node3D

@onready var sun=$sun
var sky_states=["daytime","sunset","night","dawn"]
var current_sky_states=""
#daytime 30-140
var top_color_daytime=Color(0.462,0.771,0.845)
var horizon_color_daytime=Color(1,1,1)
var ground_bottom_color_daytime=Color(0,0.634,0.235)
var ground_horizon_color_daytime=Color(0.508,0.902,0.245)
var curve_daytime=0.15
#sunset  140-180
var top_color_sunset=Color(0.232,0.489,0.548)
var horizon_color_sunset=Color(0.979,0.547,0.502)
var ground_bottom_color_sunset=Color(0,0.578,0.211)
var ground_horizon_color_sunset=Color(0.362,0.641,0.182)
var curve_sunset=0.299
#night 180-360
var top_color_night=Color(0.067,0.198,0.272)
var horizon_color_night=Color(0.577,0.565,0.531)
var ground_bottom_color_night=Color(0,0.518,0.186)
var ground_horizon_color_night=Color(0.297,0.529,0.149)
var curve_night=0.0362
#dawn 0-30
var top_color_dawn=Color(0.232,0.489,0.548)
var horizon_color_dawn=Color(0.979,0.547,0.502)
var ground_bottom_color_dawn=Color(0,0.578,0.211)
var ground_horizon_color_dawn=Color(0.362,0.641,0.182)
var curve_dawn=0.299


var sun_speed=5
var player_dead=false
var pd_timer=0
var days=1
# Called when the node enters the scene tree for the first time.
func _ready():
	sun.rotation_degrees.x=0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	if player_dead:
		pd_timer+=delta
	if pd_timer>=8:
		quit_to_menu()
	sun.rotation_degrees.x+=sun_speed*delta
	var sky_color=preload("res://sky_box/sky_box_material.tres")
#dawn
	if sun.rotation_degrees.x>=0&&sun.rotation_degrees.x<=30:
		sky_color.sky_top_color=sky_color.sky_top_color.lerp(top_color_dawn,0.01)
		sky_color.sky_horizon_color=sky_color.sky_horizon_color.lerp(horizon_color_dawn,0.01)
		sky_color.ground_bottom_color=sky_color.ground_bottom_color.lerp(ground_bottom_color_dawn,0.01)
		sky_color.ground_horizon_color=sky_color.ground_horizon_color.lerp(ground_horizon_color_dawn,0.01)
		sky_color.sky_curve=Vector2(sky_color.sky_curve,0).lerp(Vector2(curve_dawn,0),0.01).x
		current_sky_states=sky_states[3]
		
#daytime
	if sun.rotation_degrees.x>=30&&sun.rotation_degrees.x<=140:
		sky_color.sky_top_color=sky_color.sky_top_color.lerp(top_color_daytime,0.01)
		sky_color.sky_horizon_color=sky_color.sky_horizon_color.lerp(horizon_color_daytime,0.01)
		sky_color.ground_bottom_color=sky_color.ground_bottom_color.lerp(ground_bottom_color_daytime,0.01)
		sky_color.ground_horizon_color=sky_color.ground_horizon_color.lerp(ground_horizon_color_daytime,0.01)
		sky_color.sky_curve=Vector2(sky_color.sky_curve,0).lerp(Vector2(curve_daytime,0),0.01).x
		current_sky_states=sky_states[0]
#sunset 
	if sun.rotation_degrees.x>=140&&sun.rotation_degrees.x<=180:
		sky_color.sky_top_color=sky_color.sky_top_color.lerp(top_color_sunset,0.01)
		sky_color.sky_horizon_color=sky_color.sky_horizon_color.lerp(horizon_color_sunset,0.01)
		sky_color.ground_bottom_color=sky_color.ground_bottom_color.lerp(ground_bottom_color_sunset,0.01)
		sky_color.ground_horizon_color=sky_color.ground_horizon_color.lerp(ground_horizon_color_sunset,0.01)
		sky_color.sky_curve=Vector2(sky_color.sky_curve,0).lerp(Vector2(curve_sunset,0),0.01).x
		current_sky_states=sky_states[1]
		
#night
	if sun.rotation_degrees.x>=180&&sun.rotation_degrees.x<=360:
		sky_color.sky_top_color=sky_color.sky_top_color.lerp(top_color_night,0.01)
		sky_color.sky_horizon_color=sky_color.sky_horizon_color.lerp(horizon_color_night,0.01)
		sky_color.ground_bottom_color=sky_color.ground_bottom_color.lerp(ground_bottom_color_night,0.01)
		sky_color.ground_horizon_color=sky_color.ground_horizon_color.lerp(ground_horizon_color_night,0.01)
		sky_color.sky_curve=Vector2(sky_color.sky_curve,0).lerp(Vector2(curve_night,0),0.01).x
		current_sky_states=sky_states[2]
	
	if sun.rotation_degrees.x>=360:
		sun.rotation_degrees.x=0
		days+=1
func quit_to_menu():
	get_tree().quit()
	
