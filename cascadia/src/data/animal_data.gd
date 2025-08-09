@tool class_name CAnimalData extends CData

@export var animal_index : int

static func random_animal_data(id):
	var new_animal = CAnimalData.new()
	new_animal.id = id
	new_animal.animal_index = randi_range(0, 4)
	return new_animal
