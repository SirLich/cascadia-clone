@tool extends Node2D

var drag_target : Node2D
var original_parent : Node

func _ready() -> void:
	z_index = 1

func is_dragging():
	return drag_target != null
	
func _clear():
	drag_target = null
	original_parent = null
	
func _process(delta: float) -> void:
	if drag_target:
		drag_target.global_position = get_global_mouse_position()
	
func set_drag_target(target : Node2D) -> void:
	if is_dragging():
		cancel_drag()
	original_parent = target.get_parent()
	target.reparent(self, false)
	drag_target = target

func drop_on(new_parent):
	if not is_dragging():
		return
		
	drag_target.reparent(new_parent, false)
	_clear()


func destroy_dragged():
	if is_dragging():
		drag_target.queue_free()
	_clear()
	
func drop_on_with_position(new_parent, new_position):
	if not is_dragging():
		return
		
	drag_target.reparent(new_parent, false)
	drag_target.global_position = new_position
	_clear()

func is_dragged(myself):
	return drag_target == myself
	
func cancel_drag():
	if not is_dragging():
		return
		
	drag_target.reparent(original_parent, false)
	_clear()
