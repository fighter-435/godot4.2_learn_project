extends Node2D


func _process(delta):
	$NavigationRegion2D/StaticBody2D.position=get_local_mouse_position()
	$NavigationRegion2D.bake_navigation_polygon()
