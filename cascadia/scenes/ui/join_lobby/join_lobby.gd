extends Control

@export var lobby_code_lineedit : LineEdit
@export var loading_screen : Control

func _ready() -> void:
	Network.join_lobby_response.connect(on_join_lobby)
	
func on_join_lobby(success:bool, message: String, current_users : Array):
	if success:
		var lobby_scene = Game.get_game(self).change_scene_to_packed(GlobalData.lobby_scene)
		lobby_scene.configure(lobby_code_lineedit.text, false, current_users)
	else:
		Game.get_game(self).raise_notification("Failed to join lobby: " + message)

	
func _on_button_button_up() -> void:
	var lobby_code = lobby_code_lineedit.text
	if lobby_code != "":
		Network.send_action("join_lobby", {
			"lobby_code": lobby_code
		})
	else:
		Game.get_game(self).raise_notification("Lobby code may not be empty")
	
func _on_back_button_up() -> void:
	Game.get_game(self).change_scene_to_packed(GlobalData.main_menu_scene)
