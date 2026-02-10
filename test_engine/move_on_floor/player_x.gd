extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0

# Get the gravity from the project settings to be synced with RigidBody nodes.
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")
var angle =0
func _physics_process(delta):
	# Add the gravity.
	if not is_on_floor():
		velocity.y += gravity * delta

	# Handle jump.
	if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		velocity.y = JUMP_VELOCITY

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	if Input.is_action_pressed("ui_left"):#+
		if angle>0&&angle<90:
			velocity.y=SPEED
		else:
			velocity.x=-SPEED
	elif Input.is_action_pressed("ui_right"):#-
		if angle>-90&&angle<0:
			velocity.y=SPEED
		else:
			velocity.x=SPEED
	else:
		velocity.x=0
	if velocity!=Vector2(0,0):
		for index in get_slide_collision_count():
			var collision=get_slide_collision(index)
			#print(rad_to_deg(velocity.normalized().angle_to(collision.get_normal())))
			angle=rad_to_deg(velocity.normalized().angle_to(collision.get_normal()))
			$RayCast2D.rotation_degrees=rad_to_deg(velocity.normalized().angle_to(collision.get_normal()))
	else:
		angle=0
	move_and_slide()
#right下坡-58上坡-114
	if angle>-180&&angle<-90:
		print("right_up")
	elif angle>-90&&angle<0:
		print("right_down")
#left下坡+65上坡+121
	if angle>90&&angle<180:
		print("left_up")
	elif angle>0&&angle<90:
		print("left_down")
	if angle==90&&angle==-90:
		print("ground")
