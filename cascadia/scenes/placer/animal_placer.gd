@tool class_name AnimalPlacer extends Placer

func get_board() -> Board:
	return get_parent().get_parent()
	
func get_tile() -> Tile:
	return get_parent()
	
func is_valid():
	return get_tile().can_handle_animal(get_animal_data())
	
func get_animal_data():
	return DragManager.drag_target.animal_data
	
func on_handle_drop():
	var board = get_parent().get_parent() as Board
	board.add_animal(coords[0], coords[1], get_animal_data())
	DragManager.destroy_dragged()
	queue_free()
