@tool class_name HexHolder extends Control

@export var slot : Control

var is_clickable = false

func _ready() -> void:
	Network.turn_started.connect(on_turn_started)
	Network.turn_ended.connect(on_turn_ended)

func on_turn_started():
	is_clickable = true
	
func on_turn_ended():
	is_clickable = false
	
func has_child() -> bool:
	return slot.get_child_count() > 0

func set_child(new_child):
	slot.add_child(new_child)
	configure_size()
	
func configure_size():
	if has_child():
		var child = slot.get_child(0)
		var size  = child.get_calculated_size()
		custom_minimum_size = size
		child.position = size / 2
		
func _on_gui_input(event: InputEvent) -> void:
	if is_clickable:
		if event.is_action_released("left_click"):
			if has_child():
				DragManager.set_drag_target(slot.get_child(0))
			else:
				DragManager.cancel_drag()
				configure_size()

#func _on_mouse_entered() -> void:
	#is_clickable = true
#
#func _on_mouse_exited() -> void:
	#is_clickable = false
