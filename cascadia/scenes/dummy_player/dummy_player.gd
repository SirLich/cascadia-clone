class_name DummyPlayer extends MarginContainer

@export var board : Board
@export var player_label : Label

func configure(user : User, index : int, is_dummy: bool):
	board.configure(user, index, is_dummy)
	player_label.text = user.user_name

func _on_button_button_up() -> void:
	visible = false
