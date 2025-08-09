@tool extends Node

@export var hex_proto : PackedScene
@export var animal_proto : PackedScene
@export var starting_tiles : Array[CStarterTileData]

signal on_hexes_available(users : Array[User])

func _ready() -> void:
	Network.lobby_started.connect(configure_client)

var tiles = []
var current_tile = 0

const num_tiles_to_generate = 200

var animals = []
var current_animal = 0

func configure_client(users : Array[User]):
	var player_index = users.find(Network.get_local_user())
	var starting_index = player_index * 3
	
	for starting_tile in starting_tiles:
		for tile in starting_tile.tiles:
			tile.id = tiles.size()
			tiles.append(tile)
		
	current_tile = tiles.size()
	current_animal = 0
	
	for i in num_tiles_to_generate:
		tiles.append(CTileData.random_tile_data(tiles.size()))
		animals.append(CAnimalData.random_animal_data(animals.size()))
	await get_tree().process_frame
	on_hexes_available.emit(users)

func get_animal(id):
	return animals[id]
	
func get_hex(id):
	return tiles[id]

func get_tile_data() -> CTileData:
	current_tile += 1
	return tiles[current_tile - 1]
	
func create_hex() -> Tile:
	var new_hex = hex_proto.instantiate()
	new_hex.set_tile(tiles[current_tile])
	current_tile += 1
	return new_hex
	
func create_animal():
	var new_animal = animal_proto.instantiate()
	new_animal.set_animal(animals[current_animal])
	current_animal += 1
	return new_animal
