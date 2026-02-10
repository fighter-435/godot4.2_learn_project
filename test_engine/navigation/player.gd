extends CharacterBody2D

var speed=100
#var target=Vector2(976,229)
@onready var navigation_agent=$NavigationAgent2D


func _physics_process(delta):
	navigation_agent.target_position=get_global_mouse_position()
	if navigation_agent.is_navigation_finished():
		return
	var current_agent_position=global_position
	var next_path_position=navigation_agent.get_next_path_position()
	var new_velocity=next_path_position-current_agent_position
	new_velocity=new_velocity.normalized()
	new_velocity=new_velocity*speed
	velocity=new_velocity
	move_and_slide()
