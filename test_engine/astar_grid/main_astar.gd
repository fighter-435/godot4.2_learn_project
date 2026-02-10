extends Node2D

var astar_grid = AStarGrid2D.new()
func _ready():
	astar_grid.region = Rect2i(0, 0, 100, 100)
	astar_grid.cell_size = Vector2(10, 10)
	astar_grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ALWAYS
	astar_grid.update()
func _process(delta):
	#print(astar_grid.get_point_path(Vector2i(0, 0),get_local_mouse_position()))
	print(astar_grid.get_point_position(get_local_mouse_position()))
