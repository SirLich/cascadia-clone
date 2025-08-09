class_name Lobby extends Control

@export var lobby_code_lineedit : LineEdit
@export var copy_lobby_button : Button
@export var leave_button : Button
@export var start_button : Button

@export var user_entry_proto : PackedScene
@export var users : Control

var lobby_code : String
var num_users := 0

func configure(_lobby_code, is_host, current_users):
	lobby_code = _lobby_code
	lobby_code_lineedit.text = lobby_code
	
	var is_first_user = true
	for user_data in current_users:
		var new_user = User.new()
		new_user.user_id = user_data['user_id']
		new_user.user_name = user_data['user_name']
		insert_user_widget(new_user, is_first_user)
		is_first_user = false
		
	insert_user_widget(Network.get_local_user(), is_host)

	
func _ready() -> void:
	Network.user_joined_lobby.connect(on_user_joined)
	Network.user_left_lobby.connect(on_user_left)
	Network.lobby_started.connect(on_lobby_started)
	Network.leave_lobby_response.connect(on_leave_lobby)

	copy_lobby_button.button_up.connect(on_copy_lobby_button)
	leave_button.button_up.connect(leave_lobby)
	start_button.button_up.connect(_on_start_button_pressed)
	
	
func on_lobby_started(users):
	var game_scene = Game.get_game(self).change_scene_to_packed(GlobalData.game_scene)

func on_user_joined(user : User):
	insert_user_widget(user, false)

func on_user_left(user: User):
	for user_widget in users.get_children():
		if user.is_equal(user_widget.user):
			users.remove_child(user_widget)
	
func insert_user_widget(user: User, is_host : bool):
	num_users += 1
	var new_user = user_entry_proto.instantiate()
	new_user.configure(user, is_host)
	users.add_child(new_user)
	
func on_copy_lobby_button():
	DisplayServer.clipboard_set(lobby_code)

func leave_lobby():
	Network.send_action("leave_lobby", {})

func on_leave_lobby(success: bool, message: String):
	if success:
		var lobby_scene = Game.get_game(self).change_scene_to_packed(GlobalData.main_menu_scene)
	else:
		Game.get_game(self).raise_notification("Failed to leave lobby: " + message)
		
func _on_start_button_pressed() -> void:
	if num_users < 1: # TODO LIAM
		Game.get_game(self).raise_notification("Not enough users.")
	else:
		Network.start_lobby()
