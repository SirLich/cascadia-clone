class_name HexRowManager extends VBoxContainer

func _ready() -> void:
	GameManager.on_tile_placed.connect(on_tile_placed)
	GameManager.on_animal_placed.connect(on_animal_placed)
	

func get_hex_rows() -> Array[HexHolderRow]:
	var rows : Array[HexHolderRow] = []
	for child in get_children():
		if child is HexHolderRow:
			rows.append(child)
	return rows
	
func on_tile_placed(player_id, p, q, id, rotation):
	for row in get_hex_rows():
		await row.try_clear_hex(id)
		
func on_animal_placed(player_id, p, q, id):
	for row in get_hex_rows():
		row.try_clear_animal(id)
	
func populate():
	for child in get_children():
		if child is HexHolderRow:
			child.populate()
			
