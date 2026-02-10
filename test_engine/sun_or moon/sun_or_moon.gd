extends Node3D

#180-200拂晓dawn
var top_color_1=Color(0.346,0,0.275)
var horizon_color_1=Color(0.856,0.672,0.625)
var curve_sky_1=0.665
#200-320白天daytime
var top_color_2=Color(0.4,0.8,1)
var horizon_color_2=Color(1,1,1)
var curve_sky_2=0.352
#320-360夕阳sunset
var top_color_3=Color(0,0.49,0.668)
var horizon_color_3=Color(1,0.489,0.469)
var curve_sky_3=0.470
#0-180黑夜night
var top_color_4=Color(0,0.165,0.551)
var horizon_color_4=Color(0.704,0.678,0.658)
var curve_sky_4=0.310


var sun_speed=5
func _ready():
	$sun.rotation_degrees.x=180
func _process(delta):
	$camera.rotation_degrees.y+=5*delta
	var sky=preload("res://sun_or moon/sun_or_moon_sky_color.tres")
	$sun.rotation_degrees.x+=sun_speed*delta
	if $sun.rotation_degrees.x>=180&&$sun.rotation_degrees.x<=200:
		sky.sky_top_color=sky.sky_top_color.lerp(top_color_1,0.01)
		sky.sky_horizon_color=sky.sky_horizon_color.lerp(horizon_color_1,0.01)
		sky.sky_curve=Vector2(sky.sky_curve,0).lerp(Vector2(curve_sky_1,0),0.01).x
	if $sun.rotation_degrees.x>=200&&$sun.rotation_degrees.x<=320:
		sky.sky_top_color=sky.sky_top_color.lerp(top_color_2,0.004)
		sky.sky_horizon_color=sky.sky_horizon_color.lerp(horizon_color_2,0.01)
		sky.sky_curve=Vector2(sky.sky_curve,0).lerp(Vector2(curve_sky_2,0),0.01).x
	if $sun.rotation_degrees.x>=320&&$sun.rotation_degrees.x<=360:
		sky.sky_top_color=sky.sky_top_color.lerp(top_color_3,0.004)
		sky.sky_horizon_color=sky.sky_horizon_color.lerp(horizon_color_3,0.01)
		sky.sky_curve=Vector2(sky.sky_curve,0).lerp(Vector2(curve_sky_3,0),0.01).x
	if $sun.rotation_degrees.x>=0&&$sun.rotation_degrees.x<=180:
		sky.sky_top_color=sky.sky_top_color.lerp(top_color_4,0.004)
		sky.sky_horizon_color=sky.sky_horizon_color.lerp(horizon_color_4,0.01)
		sky.sky_curve=Vector2(sky.sky_curve,0).lerp(Vector2(curve_sky_4,0),0.01).x
	#sky.sky_top_color=sky.sky_top_color.lerp(Color(0,0,0,0),0.004)
	#sky.sky_horizon_color=sky.sky_horizon_color.lerp(Color(0,0,0,0),0.004)
	print($sun.rotation_degrees)
	if $sun.rotation_degrees.x>=360:
		$sun.rotation_degrees.x=0
