extends Node3D

@onready var start_button_node=$Button_start
@onready var quit_button_node=$Button_quit

func _input(event):
	Input.set_mouse_mode(3)

func _on_button_start_button_down():
	get_tree().change_scene_to_file("res://good_new_level_art.tscn")


func _on_button_quit_button_down():
	get_tree().quit()
