extends CharacterBody2D
var vel=Vector2()
var gravity=150
var speed=100
var name_="human"
var push=20
var hit=Vector2()
func _physics_process(delta):
	if Input.is_action_pressed("up"):
		vel.y=-speed
	elif Input.is_action_pressed("down"):
		vel.y=speed
	else:
		vel.y=0
	if Input.is_action_pressed("left"):
		vel.x=-speed
	elif Input.is_action_pressed("right"):
		vel.x=speed
	else:
		vel.x=0
	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		hit=collision.get_normal()*push
	if get_slide_collision_count()==0:
		hit=Vector2(0,0)
		
	velocity=vel+hit
	move_and_slide()
