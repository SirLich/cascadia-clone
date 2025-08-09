class_name Game extends Control

@export var loading_screen : Control
@export var notification_slot : Control
@export var notification_prototype : PackedScene

func change_scene_to_packed(packed : PackedScene):
	var slot = get_child(0)
	slot.get_child(0).queue_free()
	var new_scene = packed.instantiate()
	slot.add_child(new_scene)
	return new_scene
	
func set_loading_screen_shown(value):
	loading_screen.visible = value
	if value == false:
		current_loading_key = ""

var current_loading_key : String

func set_loading_with_timout(key : String, length: float, message : String, callback : Callable):
	current_loading_key = key
	set_loading_screen_shown(true)
	await get_tree().create_timer(length).timeout
	if current_loading_key == key:
		set_loading_screen_shown(false)
		raise_notification(message)
		callback.call()
	
func clear_loading(key : String):
	if current_loading_key == key:
		set_loading_screen_shown(false)
		
static func get_game(context : Node) -> Game:
	return context.get_tree().get_first_node_in_group("GAME")
	
func raise_notification(value):
	var new_notification = notification_prototype.instantiate()
	new_notification.configure(value)
	notification_slot.add_child(new_notification)
