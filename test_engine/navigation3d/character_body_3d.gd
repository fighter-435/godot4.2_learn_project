extends CharacterBody3D

var speed=4
@onready var agent=$NavigationAgent3D
var target=Vector3(-3.777,0,-5.234)
var vel=Vector2()
func _physics_process(delta):
	agent.target_position=target
	if agent.is_navigation_finished():
		return
	vel=agent.get_next_path_position()-global_position
	vel=vel.normalized()
	vel=vel*speed
	velocity=vel
	move_and_slide()
