@tool extends Node2D

@export var sprite : Sprite2D
var animal_data : CAnimalData

func get_calculated_size():
	return sprite.texture.get_size() * scale
	
func _ready() -> void:
	set_animal(animal_data)

func set_animal(new_data):
	animal_data = new_data
	refresh_visuals()
	
func refresh_visuals():
	if animal_data:
		sprite.texture = GlobalData.animal_textures[animal_data.animal_index]
