extends RigidBody3D
var health_N=100
var tag="medicine_box"
var function_text="restore health"
@onready var anim_tree=$AnimationPlayer/AnimationTree.get("parameters/playback")
@onready var area=$Area3D
func cure(player):
	player.health=health_N
func _ready():
	anim_tree.start("close")
func _process(delta):
	if area.has_overlapping_bodies():
		anim_tree.travel("open")
	else:
		anim_tree.travel("close")
