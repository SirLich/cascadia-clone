extends Node

## Called when a tile is placed by an actual player
signal on_tile_placed(player_id, p, q, id, rotation)

## Called when an animal is placed by an actual player
signal on_animal_placed(player_id, p, q, id)

## Call this function to replicate a tile placement to other peers
@rpc("any_peer", "reliable")
func place_tile(p, q, id):
	var player_id = multiplayer.get_remote_sender_id()
	on_tile_placed.emit(player_id, p, q, id)
	
## Call this function to replicate animal placement to other peers
@rpc("any_peer", "reliable")
func place_animal(p, q, id):
	var player_id = multiplayer.get_remote_sender_id()
	on_animal_placed.emit(player_id, p, q, id)
