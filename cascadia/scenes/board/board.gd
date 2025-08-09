@tool class_name Board extends Node2D

@export var tile_proto : PackedScene
@export var animal_proto : PackedScene
@export var placer_proto : PackedScene
@export var animal_placer_proto : PackedScene
@export var tile_width : int
@export var camera: Camera2D

var grid = []
var taken_squares = []

var user : User
var index : int
var is_dummy : bool

func _ready() -> void:
	GameManager.on_tile_placed.connect(place_dummy_tile)
	GameManager.on_animal_placed.connect(place_dummy_animal)

func configure(user : User, index : int, is_dummy: bool):
	print("Configuring board with " + str(index) + " " + str(user.user_name) + ": " + str(is_dummy))
	self.user = user
	self.index = index
	self.is_dummy = is_dummy
	
	prepare_grid()
	fill_grid(index)
	
func prepare_grid():
	for i in range(100):
		grid.append([])
		taken_squares.append([])
		for j in range(100):
			grid[i].append(null)
			taken_squares[i].append(false)
			
static func hex_to_world(q, r, s) -> Vector2:
	var x = s * (sqrt(3) * q  +  sqrt(3)/2 * r)
	var y = s * (                         3./2 * r)
	return Vector2(x, y)

func add_animal(q, r, animal_data):
	var new_animal = animal_proto.instantiate()
	new_animal.set_animal(animal_data)
	new_animal.global_position = hex_to_world(q, r, tile_width)
	add_child(new_animal)
	
	Network.send_game_action({
		"action": "place_animal",
		"x": q,
		"y": r,
		"id": animal_data.id,
	})
	
func add_tile(q, r, tile_data, send_action):
	grid[q][r] = tile_data
	
	var new_tile : Tile = tile_proto.instantiate()
	new_tile.set_tile(tile_data)
	new_tile.global_position = hex_to_world(q, r, tile_width)
	add_child(new_tile)
	
	if send_action:
		Network.send_game_action({
			"action": "place_tile",
			"x": q,
			"y": r,
			"id": tile_data.id,
			"rotation": tile_data.rotation
		})
	
	if not is_dummy:
		var new_animal_placer = animal_placer_proto.instantiate()
		new_animal_placer.coords = [q, r]
		new_tile.add_child(new_animal_placer)

		for neighbor in get_neighbors(q, r):
			var x = neighbor[0]
			var y = neighbor[1]
			
			if is_occupied(x, y):
				continue
				
			var new_neighbor = placer_proto.instantiate()
			new_neighbor.global_position = hex_to_world(x, y, tile_width)
			new_neighbor.coords = [x, y]
			taken_squares[x][y] = true
			add_child(new_neighbor)
	
	return new_tile

func is_occupied(p, q):
	return grid[p][q] != null or taken_squares[p][q] == true
	
func get_neighbors(p, q):
	var neighbors = []
	for i in range(-1, 2, 1):
		for j in range(-1, 2, 1):
			if abs(i + j) != 2 and not (i == 0 and j == 0):
				neighbors.append([p + i, q + j])
	return neighbors
	
func fill_grid(index : int):
	var starting_tiles = HexManager.starting_tiles[index].tiles

	var center = add_tile(50, 50, starting_tiles[0], false)
	add_tile(50, 51, starting_tiles[1], false)
	add_tile(49, 51, starting_tiles[2], false)
	
	if center:
		camera.global_position = center.global_position


func place_dummy_animal(player_id, p, q, id):
	if is_dummy and player_id == user.user_id:
		var new_animal = animal_proto.instantiate()
		new_animal.set_animal(HexManager.get_animal(id))
		new_animal.global_position = hex_to_world(p, q, tile_width)
		add_child(new_animal)
	
func place_dummy_tile(player_id, p, q, id, rotation):
	if is_dummy and player_id == user.user_id:
		var new_tile : Tile = tile_proto.instantiate()
		new_tile.set_tile(HexManager.get_hex(id))
		new_tile.set_tile_rotation(rotation)
		new_tile.global_position = hex_to_world(p, q, tile_width)
		add_child(new_tile)
		
		return new_tile
