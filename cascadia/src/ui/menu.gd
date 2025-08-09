extends Control

@export var player_button_slot : Control
@export var dummy_players_slot : Control
@export var button_proto : PackedScene
@export var dummy_player_proto : PackedScene

@export var player_board : Board
@export var hex_row_manager : HexRowManager

func _ready() -> void:
	HexManager.on_hexes_available.connect(on_hexes_available)
	Network.turn_started.connect(on_turn_started)
	Network.turn_ended.connect(on_turn_ended)

func on_turn_started():
	pass
	
func on_turn_ended():
	pass
	
func on_hexes_available(users : Array[User]):
	var id = 0
	var local_user = Network.get_local_user()
	
	for user in users:
	
		# Sidebar Player
		var sidebar_player : SidebarPlayer = button_proto.instantiate()
		sidebar_player.configure(user)
		player_button_slot.add_child(sidebar_player)
		
		if user.is_local_user():
			player_board.configure(user, id, false)
		else:
			# Dummy
			var new_dummy : DummyPlayer = dummy_player_proto.instantiate()
			dummy_players_slot.add_child(new_dummy)
			new_dummy.configure(user, id, true)
			new_dummy.visible = false
			
			# Button connect
			sidebar_player.on_clicked.connect(on_visibility_button_pushed.bind(new_dummy))

		id += 1
	
	hex_row_manager.populate()

func on_visibility_button_pushed(scene : Control):
	scene.visible = true
