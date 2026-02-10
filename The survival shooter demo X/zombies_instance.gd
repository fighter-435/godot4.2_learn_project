extends Node3D
var zombies_ins_nodes=[]
@onready var root_node=$".."

func _ready():
	zombies_ins_nodes=self.get_children(false)
	Ins()
func Ins():
	for z in range(zombies_ins_nodes.size()):
		zombies_ins_nodes[z].root_node=root_node
		
