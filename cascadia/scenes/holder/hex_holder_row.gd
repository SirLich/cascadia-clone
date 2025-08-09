@tool class_name HexHolderRow extends HBoxContainer

@export var hex_holder : HexHolder
@export var animal_holder : HexHolder

func has_hex():
	return hex_holder.has_child()

func has_animal():
	return animal_holder.has_child()
	
func populate():
	if not has_hex():
		var new_hex = HexManager.create_hex()
		hex_holder.set_child(new_hex)
	
	if not has_animal():
		var new_animal = HexManager.create_animal()
		animal_holder.set_child(new_animal)
		
func try_clear_hex(id):
	if has_hex():
		var child = hex_holder.slot.get_child(0) 
		if child.tile_data.id == id:
			var tween = get_tree().create_tween()
			tween.tween_property(child, "scale", Vector2(0, 0), 1)
			
			await tween.finished
			child.queue_free()
		
func try_clear_animal(id):
	if has_animal() and animal_holder.slot.get_child(0).animal_data.id == id:
		animal_holder.slot.get_child(0).queue_free()
