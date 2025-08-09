class_name SidebarPlayer extends VBoxContainer

signal on_clicked

var is_focused = false
var _user : User

@export var user_label : Label
@export var user_profile : TextureRect
@export var turn_sprite : Sprite2D

func _ready() -> void:
	Network.on_turn.connect(on_turn)
	
func on_turn(user : User):
	turn_sprite.visible = user.is_equal(_user)

func configure(user : User) -> void:
	_user = user
	user_label.text = user.user_name
	turn_sprite.visible = false
	
func _on_mouse_entered() -> void:
	is_focused = true
	
func _on_mouse_exited() -> void:
	is_focused = false
	
func _on_gui_input(event: InputEvent) -> void:
	if event.is_action_pressed("left_click") and is_focused:
		on_clicked.emit()
