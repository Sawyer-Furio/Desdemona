class_name RoomGeneration
extends Node

@export var map_size: int = 7
@export var rooms_to_generate: int = 12
var room_count: int = 0
var map: Array[bool]
var rooms: Array[Room] = []
var room_pos_offset: float = 1000
var first_room_x: int = 3
var first_room_y: int = 3
var first_room: Room
var room_scene: PackedScene = preload("res://Scenes/Rooms/room_template.tscn")

@export var first_room_scene: PackedScene
@export var boss_room: PackedScene
@export var room_scenes: Array[PackedScene]
@export var player: CharacterBody2D


func _ready():
	randomize()
	_generate()
	# room layout preview
	# for y in range(map_size):
	#     var line: String = ""
	#     for x in range(map_size):
	#         line += "# " if _get_map(x, y) else "  "
	#     print(line)


func _generate():
	room_count = 0
	map = []
	map.resize(map_size * map_size)
	for i in range(map.size()):
		map[i] = false

	# start the check room chain at the center of the grid
	_check_room(first_room_x, first_room_y, Vector2.ZERO, true)

	# once we've defined our map, spawn in the room scenes
	_instantiate_rooms()


func _check_room(x: int, y: int, desired_direction: Vector2, is_first_room: bool = false):
	# return if we've created enough rooms
	if room_count >= rooms_to_generate:
		return

	# return if out of bounds
	if x < 0 or x >= map_size or y < 0 or y >= map_size:
		return

	# return if room already exists
	if _get_map(x, y):
		return

	room_count += 1
	_set_map(x, y, true)

	# define the directions we want to expand in
	var go_north: bool = randf() > (0.2 if desired_direction == Vector2.UP else 0.8)
	var go_south: bool = randf() > (0.2 if desired_direction == Vector2.DOWN else 0.8)
	var go_east: bool = randf() > (0.2 if desired_direction == Vector2.RIGHT else 0.8)
	var go_west: bool = randf() > (0.2 if desired_direction == Vector2.LEFT else 0.8)

	# continue the check room chain in those directions
	if go_north or is_first_room:
		_check_room(x, y - 1, Vector2.UP if is_first_room else desired_direction)
	if go_south or is_first_room:
		_check_room(x, y + 1, Vector2.DOWN if is_first_room else desired_direction)
	if go_east or is_first_room:
		_check_room(x + 1, y, Vector2.RIGHT if is_first_room else desired_direction)
	if go_west or is_first_room:
		_check_room(x - 1, y, Vector2.LEFT if is_first_room else desired_direction)


func _get_map(x: int, y: int) -> bool:
	return map[x + y * map_size]


func _set_map(x: int, y: int, value: bool):
	map[x + y * map_size] = value


func _get_map_index(room: Room) -> Vector2i:
	return Vector2i(room.global_position / room_pos_offset)


func get_room_from_map(x: int, y: int) -> Room:
	for room in rooms:
		var pos = _get_map_index(room)
		if pos.x == x and pos.y == y:
			return room
	return null


func _decide_boss_room() -> Vector2:
	var i = 0
	while i < 100:
		var x = randi_range(0, map_size - 1)
		var y = randi_range(0, map_size - 1)
		if first_room_x == x and first_room_y == y:
			i += 1
			continue
		if _get_map(x, y):
			return Vector2(x, y)
		i += 1
	return Vector2.ZERO


func _instantiate_rooms():
	rooms.clear()
	var boss_room_pos: Vector2 = _decide_boss_room()
	print("Boss room decided at:", boss_room_pos)

	# Instantiate rooms based on the map
	for x in range(map_size):
		for y in range(map_size):
			if not _get_map(x, y):
				continue

			var is_first_room: bool = (x == first_room_x and y == first_room_y)
			var room_instance: Room = null
			var scene_index: int = 0
			# Choose the correct scene to instantiate
			if is_first_room:
				if first_room_scene:
					room_instance = first_room_scene.instantiate() as Room
				else:
					push_error("First room scene not assigned! Skipping room at (" + str(x) + "," + str(y) + ")")
					continue
			elif x == boss_room_pos.x and y == boss_room_pos.y:
				print("Placing boss room at:", x, y)
				if boss_room:
					room_instance = boss_room.instantiate() as Room
				else:
					push_error("Boss room scene not assigned! Skipping room at (" + str(x) + "," + str(y) + ")")
					continue
			else:
				if room_scenes.size() == 0:
					push_error("room_scenes array is empty! Cannot instantiate room at (" + str(x) + "," + str(y) + ")")
					continue
				scene_index = randi_range(0, room_scenes.size() - 1)
				var what_is_this = room_scenes[scene_index].instantiate()
				room_instance = room_scenes[scene_index].instantiate() as Room

			# Safety check
			if room_instance == null:
				push_error("Failed to instantiate room at  (" + str(x) + "," + str(y) + str(scene_index) + ")")
				continue

			# Add room to the scene tree safely using deferred call
			var parent_node = get_parent()
			if parent_node:
				parent_node.add_child.call_deferred(room_instance)
			else:
				add_child.call_deferred(room_instance)  # fallback to self

			# Set room position and track it
			room_instance.global_position = Vector2(x, y) * room_pos_offset
			rooms.append(room_instance)

			# Mark first room
			if is_first_room:
				first_room = room_instance

			# Initialize the room
			room_instance.initialize()

	# Connect neighbors after all rooms are instantiated
	for room in rooms:
		var map_pos: Vector2i = _get_map_index(room)
		var x = map_pos.x
		var y = map_pos.y

		if y > 0 and _get_map(x, y - 1):
			var north_room = get_room_from_map(x, y - 1)
			if north_room:
				room.call_deferred("set_neighbor", Room.Direction.NORTH, north_room)

		if y < map_size - 1 and _get_map(x, y + 1):
			var south_room = get_room_from_map(x, y + 1)
			if south_room:
				room.call_deferred("set_neighbor", Room.Direction.SOUTH, south_room)

		if x < map_size - 1 and _get_map(x + 1, y):
			var east_room = get_room_from_map(x + 1, y)
			if east_room:
				room.call_deferred("set_neighbor", Room.Direction.EAST, east_room)

		if x > 0 and _get_map(x - 1, y):
			var west_room = get_room_from_map(x - 1, y)
			if west_room:
				room.call_deferred("set_neighbor", Room.Direction.WEST, west_room)

	# Spawn the player in the first room
	if first_room and player:
		first_room.player_enter.call_deferred(Room.Direction.NORTH, player, true)
