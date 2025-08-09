class_name UserEntry extends HBoxContainer

@export var label : Label
@export var host_checkbox : CheckBox

var user : User

func configure(_user : User, is_host : bool):
	user = _user
	label.text = _user.user_name
	host_checkbox.set_pressed_no_signal(is_host)
