@tool class_name TilePlacer extends Placer

func on_handle_drop():
	var board = get_parent() as Board
	board.add_tile(coords[0], coords[1], DragManager.drag_target.tile_data, true)
	DragManager.destroy_dragged()
	queue_free()
