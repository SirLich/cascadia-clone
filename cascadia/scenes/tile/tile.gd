@tool class_name Tile extends Node2D

@export var tile_data : CTileData
@export var sprite : Sprite2D
var animal_textures = GlobalData.animal_textures

@export var group_a : Node2D
@export var group_b : Node2D
@export var group_c : Node2D

@export var animal_a1 : Sprite2D
@export var animal_b1 : Sprite2D
@export var animal_b2 : Sprite2D
@export var animal_c1 : Sprite2D
@export var animal_c2 : Sprite2D
@export var animal_c3 : Sprite2D


func set_tile(new_tile):
	tile_data = new_tile
	refresh_visuals()

func set_tile_rotation(rotation):
	tile_data.rotation = rotation
	refresh_visuals()
	
func rotate_tile(direction):
	tile_data.rotation = (tile_data.rotation + direction) % 6
	refresh_visuals()
	
func can_handle_animal(animal_data : CAnimalData):
	return animal_data.animal_index == tile_data.animal_a_index or \
	animal_data.animal_index == tile_data.animal_b_index or \
	animal_data.animal_index == tile_data.animal_c_index
	
func refresh_visuals():
	if tile_data:
		sprite.material.set_shader_parameter("terrain_a", tile_data.biome_a)
		sprite.material.set_shader_parameter("terrain_b", tile_data.biome_b)
		sprite.material.set_shader_parameter("rotate_index", tile_data.rotation)
		
		animal_a1.texture = animal_textures[tile_data.animal_a_index]
		animal_b1.texture = animal_textures[tile_data.animal_a_index]
		animal_c1.texture = animal_textures[tile_data.animal_a_index]
		
		animal_b2.texture = animal_textures[tile_data.animal_b_index]
		animal_c2.texture = animal_textures[tile_data.animal_b_index]
		
		animal_c3.texture = animal_textures[tile_data.animal_c_index]
		
		if tile_data.num_animals == 1:
			group_a.visible = true
		if tile_data.num_animals == 2:
			group_b.visible = true
		if tile_data.num_animals == 3:
			group_c.visible = true
		
func get_calculated_size():
	return sprite.texture.get_size() * scale
	
func _input(event: InputEvent) -> void:
	if event.is_action_released("right_click"):
		if DragManager.is_dragged(self):
			rotate_tile(1)
