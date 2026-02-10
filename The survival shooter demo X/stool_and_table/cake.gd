extends RigidBody3D

var tag="food"
var hunger_N=30
var function_text="eat the food"
func eat(player):
	player.hunger+=hunger_N
	self.visible=false
	$CollisionShape3D.disabled=true
