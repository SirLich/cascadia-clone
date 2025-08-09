extends Control

@export var user_name : LineEdit
@export var timer : Timer

var do_forced_login = true

func _ready() -> void:
	if GlobalData.auto_login:
		auto_login()
	else:
		login()

func auto_login():
	const delay = 0.5
	Network.connect_to_server()
	await get_tree().create_timer(delay).timeout
	Network.register_user("Bob")
	await get_tree().create_timer(delay).timeout
	Network.join_lobby("test")
	await get_tree().create_timer(delay).timeout
	Network.start_lobby()
	await get_tree().create_timer(delay).timeout
	Game.get_game(self).change_scene_to_packed(GlobalData.game_scene)

func login():
	Network.connect_to_server()
	Network.websocket_connection_created.connect(on_websocket_connection_created)
	Game.get_game(self).set_loading_with_timout("WebsocketConnection", 5.0, "Could not establish a connection with the server.", on_connection_failed)
	
func on_connection_failed():
	pass
	
func on_websocket_connection_created():
	Game.get_game(self).clear_loading("WebsocketConnection")
	Network.client_registered.connect(on_client_registered)

func on_client_registered(success: bool, message: String):
	Game.get_game(self).set_loading_screen_shown(false)

	if success:
		timer.stop()
		Game.get_game(self).change_scene_to_packed(GlobalData.main_menu_scene)
	else:
		Game.get_game(self).raise_notification(message)
		
func _on_button_button_up() -> void:
	if user_name.text != "":
		Game.get_game(self).set_loading_screen_shown(true)
		timer.start()
		Network.register_user(user_name.text)
	else:
		Game.get_game(self).raise_notification("Player name cannot be empty.")

func _on_login_timout_timeout() -> void:
	Game.get_game(self).set_loading_screen_shown(false)
	Game.get_game(self).raise_notification("Login failed: Server timed out.")
