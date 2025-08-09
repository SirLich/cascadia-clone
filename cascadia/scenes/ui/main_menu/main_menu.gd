extends Control

@export var join_button : Button
@export var create_button : Button

func _ready() -> void:
	join_button.button_up.connect(join_lobby)
	create_button.button_up.connect(create_lobby)
	Network.create_lobby_response.connect(on_create_lobby)
	
func on_create_lobby(success: bool, message: String, lobby_code: String) -> void:
	Game.get_game(self).set_loading_screen_shown(false)
	
	if success:
		var lobby_scene = Game.get_game(self).change_scene_to_packed(GlobalData.lobby_scene)
		lobby_scene.configure(lobby_code, true, [])
	else:
		Game.get_game(self).raise_notification("Lobby creation failed: " + message)
		
func create_lobby() -> void:
	Game.get_game(self).set_loading_screen_shown(true)
	Network.send_action("create_lobby", {})

func join_lobby() -> void:
	Game.get_game(self).change_scene_to_packed(GlobalData.join_lobby_scene)
