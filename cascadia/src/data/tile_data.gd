class_name CTileData extends CData

@export_enum("Grassland", "Swamp", "Forest", "Mountains", "Water") var biome_a : int
@export_enum("Grassland", "Swamp", "Forest", "Mountains", "Water") var biome_b : int
@export var rotation : int

@export var num_animals : int

@export_enum("Bear", "Lynx", "Goat", "Ospray", "Otter") var animal_a_index : int = -1
@export_enum("Bear", "Lynx", "Goat", "Ospray", "Otter") var animal_b_index : int = -1
@export_enum("Bear", "Lynx", "Goat", "Ospray", "Otter") var animal_c_index : int = -1

static func random_tile_data(id):
	var new_tile = CTileData.new()
	
	new_tile.id = id
	
	new_tile.biome_a = randi_range(0, 4)
	new_tile.biome_b = randi_range(0, 4)
	
	new_tile.num_animals = randi_range(1, 3)
	new_tile.animal_a_index = randi_range(0, 4)
	if new_tile.num_animals > 1:
		new_tile.animal_b_index = randi_range(0, 4)
	if new_tile.num_animals > 2:
		new_tile.animal_c_index = randi_range(0, 4)
	
	return new_tile
