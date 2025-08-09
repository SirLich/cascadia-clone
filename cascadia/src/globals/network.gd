extends Node

const URL = "ws://localhost:1998"

var peer = WebSocketPeer.new()

signal websocket_connection_created

signal client_registered(success: bool, message: String)

signal turn_started
signal turn_ended

signal create_lobby_response(success: bool, message: String, lobby_code: String)
signal join_lobby_response(success: bool, message: String, current_users : Array)
signal leave_lobby_response(success: bool, message: String)

signal lobby_started(ordered_users : Array[User])

signal user_joined_lobby(user : User)
signal user_left_lobby(user : User)

signal on_turn(user : User)

var user_id = ""
var user_name = ""
var seed = 0
var turn = 0

## Users in the lobby
var users : Array[User] = []
var num_users = 0
var player_index = 0

var is_connected = false

func get_local_user() -> User:
	var new_user = User.new()
	new_user.user_id = user_id
	new_user.user_name = user_name
	return new_user

func _ready() -> void:
	connect_to_server()

func _notification(what):
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		Network.send_action("unregister_client", {})
		peer.close()
		get_tree().quit()

func register_user(_user_name):
	user_name = _user_name
	send_action("register_client", {
		"user_name": _user_name
	})

func send_game_action(dict : Dictionary):
	send_action("game_action", {
		"game_action": dict
	})

func join_lobby(lobby_code):
	self.send_action("join_lobby", {
		"lobby_code": lobby_code
	})

func start_lobby():
	self.send_action("start_lobby", {})
	
func send_action(action : String, dict : Dictionary):
	dict["action"] = action
	peer.send_text(JSON.stringify(dict))
	
func connect_to_server():
	peer.connect_to_url(URL)
	
func _process(delta: float) -> void:
	peer.poll()
	
	var state = peer.get_ready_state()
	
	if state == WebSocketPeer.STATE_OPEN:
		if not is_connected:
			is_connected = true
			websocket_connection_created.emit()
			
		while peer.get_available_packet_count():
			if peer.get_available_packet_count() > 0:
				var packet = peer.get_packet()
				if packet != null:
					var data_string = packet.get_string_from_utf8()
					var data = JSON.parse_string(data_string)
					_handle_packet(data)
	elif state == WebSocketPeer.STATE_CLOSING:
		pass
	elif state == WebSocketPeer.STATE_CLOSED:
		pass
		
func _handle_packet(data):
	if "action" not in data:
		return
	var action = data["action"]
	
	if action == "notification":
		_handle_notification(data)
	if action == "game_action":
		_handle_game_action(data)

func end_turn():
	Network.send_game_action({
		"action": "end_turn"
	})
	turn_ended.emit()
	
func _handle_game_action(data):
	var game_action = data["game_action"]
	var action = game_action["action"]
	var user_id = data["client_id"]
	
	if action == "place_tile":
		_place_tile(user_id, game_action)
	if action == "place_animal":
		_place_animal(user_id, game_action)
	
func _place_tile(user_id, game_action):
	GameManager.on_tile_placed.emit(user_id, game_action['x'], game_action['y'], game_action['id'], game_action['rotation'])
	
func _place_animal(user_id, game_action):
	GameManager.on_animal_placed.emit(user_id, game_action['x'], game_action['y'], game_action['id'])
	
func _handle_notification(data):
	var message = ""
	if "message" in data:
		message = data["message"]
	
	if "notification" not in data:
		return
	var notification = data["notification"]
	
	var success = true
	if "success" in data:
		success = data["success"]
	
	if notification == "REGISTER_CLIENT_RESPONSE":
		user_id = data["user_id"]
		client_registered.emit(success, message)
	if notification == "TURN_STARTED":
		turn_started.emit()
	if notification == "CREATE_LOBBY_RESPONSE":
		create_lobby_response.emit(success, message, data.get("lobby_code", ""))
	if notification == "JOIN_LOBBY_RESPONSE":
		join_lobby_response.emit(success, message, data.get("current_users"))
		for user in data.get("current_users", []):
			var new_user = User.new()
			new_user.user_id = user["user_id"]
			new_user.user_name = user["user_name"]
			users.append(new_user)
		num_users = users.size()
		player_index = users.find(Network.get_local_user())
	if notification == "LEAVE_LOBBY_RESPONSE":
		leave_lobby_response.emit(success, message)
	if notification == "USER_JOINED_LOBBY":
		var user = User.new()
		user.user_id = data["user_id"]
		user.user_name = data["user_name"]
		user_joined_lobby.emit(user)
		users.append(user)
	if notification == "USER_LEFT_LOBBY":
		# TODO Liam: Add User.from_json() or something
		var user = User.new()
		user.user_id = data["user"]["user_id"]
		user.user_name = data["user"]["user_name"]
		
		user_left_lobby.emit(user)
		
	if notification == "LOBBY_STARTED":
		seed = data["seed"]
		seed(seed)
		
		var my_users : Array[User] = []
		for user in data["ordered_users"]:
			var new_user = User.new()
			new_user.user_id = user["user_id"]
			new_user.user_name = user["user_name"]
			my_users.append(new_user)
			
		lobby_started.emit(my_users)
