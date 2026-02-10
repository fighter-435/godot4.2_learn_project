extends Node2D


@onready var main=$".."


func _process(delta):
	look_at(get_global_mouse_position())
	if Input.is_action_just_pressed("shoot"):
		var b=preload("res://instance/bullet.tscn")
		var bullet=b.instantiate()
		bullet.position=$shoot_point.get_global_position()
		bullet.rotation=$shoot_point.get_global_rotation()
		main.add_child(bullet)
	
