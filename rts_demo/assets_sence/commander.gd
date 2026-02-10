extends Node2D

@onready var screen_size = self.get_viewport().size
@onready var select_area_node=$select
@onready var polygon_node=$select/Polygon2D
@onready var polygon_collision_node=$select/CollisionPolygon2D
var move_speed=20
var mouse_local_pos=Vector2()
var units=[]

var mouse_global_pos=Vector2()
func _input(event):
	Input.set_mouse_mode(3)
func _process(delta):
	camera_move()
	mouse_local_pos=self.get_local_mouse_position()
	mouse_global_pos=self.get_global_mouse_position()
	select()
	give_order()
func camera_move():
	var mouse_pos=get_viewport().get_mouse_position()
	if polygon_size<100:
		if mouse_pos.x>=screen_size.x-10:
			self.position.x+=move_speed
		if mouse_pos.x<=10:
			self.position.x-=move_speed
		if mouse_pos.y>=screen_size.y-10:
			self.position.y+=move_speed
		if mouse_pos.y<=10:
			self.position.y-=move_speed
	self.position.x=clamp(self.position.x,0,$"..".width)
	self.position.y=clamp(self.position.y,0,$"..".height)



var mouse_pos_list=[]
var polygon_size=0
@onready var point_select_node=$point_select
func select():
	
	var point1=Vector2()
	var point2=Vector2()
	var point3=Vector2()
	var point4=Vector2()
	point_select_node.position=mouse_local_pos
	if Input.is_action_pressed("select_button"):
		mouse_pos_list.append(mouse_local_pos)
		point1=Vector2(mouse_pos_list[0])
		point4=Vector2(mouse_pos_list[mouse_pos_list.size()-1])
		polygon_size=abs((point4.x-point1.x)*(point4.y-point1.y))#100
	else:
		mouse_pos_list=[]
		polygon_size=0
	
	point2=Vector2(point4.x,point1.y)
	point3=Vector2(point1.x,point4.y)
	
	polygon_node.polygon[3]=point1
	polygon_node.polygon[1]=point4
	polygon_node.polygon[0]=point2
	polygon_node.polygon[2]=point3
	if polygon_size>=100:
		polygon_collision_node.polygon=polygon_node.polygon
	if Input.is_action_pressed("select_button")==false:
		if select_area_node.has_overlapping_bodies():
			units=select_area_node.get_overlapping_bodies()
			polygon_collision_node.polygon=[]
		await(get_tree().create_timer(0.05).timeout)
		polygon_collision_node.polygon=[]
	if Input.is_action_just_pressed("cancel_button"):
		if units.size()>0:
			units=[]
	if Input.is_action_just_pressed("select_button"):
		if polygon_size<100:
			if point_select_node.has_overlapping_bodies():
				units=[]
				units.append(point_select_node.get_overlapping_bodies()[0])
	#if polygon_size>=100:
	#	pass
	#else:
	#	select_point()

	
func give_order():
	if polygon_size<100:
		if Input.is_action_just_released("select_button"):
				if units.size()>0:
					if point_select_node.has_overlapping_bodies()==false:
						for u in range(units.size()):
							units[u].target=mouse_global_pos
							units[u].state="moving"
	else:
		units=[]
	

