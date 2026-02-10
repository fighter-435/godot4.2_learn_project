extends CharacterBody2D
var target=Vector2()
@onready var agent=$NavigationAgent2D
var state="idle"
var speed=80
var max_speed=100
var type="unit_tanks"
@onready var selected_icon=$TankSelect
@onready var avoid_area_node=$avoid_area
var area_col=[]
func _ready():
	target=self.get_global_transform().origin
	
	
var gl_left=Vector2()
func _physics_process(delta):
	gl_left=($basis/left.get_global_transform().origin-self.get_global_transform().origin).normalized()
	agent.target_position=target
	area_col=avoid_area_node.get_overlapping_bodies()
	velocity.x=clamp(velocity.x,0,max_speed)
	velocity.y=clamp(velocity.y,0,max_speed)
	if self.get_global_transform().origin.distance_to(target)<=20:
		state="idle"
	if state=="moving":
		if agent.is_navigation_finished():
			return
		var current_agent_position=global_position
		var next_path_position=agent.get_next_path_position()
		var new_velocity=next_path_position-current_agent_position
		new_velocity=new_velocity.normalized()
		new_velocity=new_velocity*speed
		velocity=new_velocity
		$TankBody.look_at(next_path_position)
		$Barrel.look_at(next_path_position)
		$basis.look_at(next_path_position)
		move_and_slide()
	#for index in get_slide_collision_count():
	#	var collision=get_slide_collision(index)
	#	if collision.get_collider().type=="unit_tanks":
	#		if collision.get_collider().state=="idle":
	#			collision.get_collider().velocity=-collision.get_normal()*push
	#			collision.get_collider().move_and_slide()
	#var collision=move_and_collide(velocity*delta,true)
	#if collision:
	#	if collision.get_collider().type=="unit_tanks":
	#		collision.get_collider().velocity=-collision.get_normal()*push
	#		collision.get_collider().move_and_slide()
	#	else:
	#		velocity=collision.get_normal()
	#		move_and_slide()
	#	print(collision.get_collider())
	if avoid_area_node.has_overlapping_bodies():
		for a in range(area_col.size()):
			if area_col[a]!=self:
				area_col[a].push_move((area_col[a].get_global_transform().origin-self.get_global_transform().origin).normalized()*speed)

func push_move(push_vec):
	velocity=push_vec
	move_and_slide()
