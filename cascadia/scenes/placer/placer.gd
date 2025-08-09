@tool class_name Placer extends Node2D

@export var script_type : Script

var can_drop = false
var coords = []

func is_valid():
	return true
	
func _process(delta: float) -> void:
	if not Engine.is_editor_hint():
		visible = is_dragging() and is_valid()

func is_dragging() -> bool:
	if DragManager.is_dragging():
		if DragManager.drag_target.get_script().get_global_name() == script_type.get_global_name():
			return true
	return false
	
func _on_control_gui_input(event: InputEvent) -> void:
	if event.is_action("left_click"):
		if is_dragging() and is_valid():
			on_handle_drop()
			
func _on_control_mouse_entered() -> void:
	can_drop = true
	
func _on_control_mouse_exited() -> void:
	can_drop = false
	

func on_handle_drop():
	pass
