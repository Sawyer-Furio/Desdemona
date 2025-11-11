# room.gd
extends StaticBody2D
class_name Room

# Directions for room entrances
enum Direction { NORTH, SOUTH, EAST, WEST }

# Exported variables
@export var doors_always_open: bool = false
var force_doors_open: bool = false

# Room entrances
@onready var entrance_north: RoomEntrance = $Entrance_North
@onready var entrance_south: RoomEntrance = $Entrance_South
@onready var entrance_east: RoomEntrance = $Entrance_East
@onready var entrance_west: RoomEntrance = $Entrance_West

# Enemy tracking
var enemies_in_room: int = 0

func _ready():
	# Add this room to the "Room" group
	add_to_group("Room")

	# Connect to global enemy defeat signal
	GlobalSignals.OnDefeatEnemy.connect(_on_defeat_enemy)

	# Initialize enemies in the room
	for child in get_children():
		if child is Enemy:
			enemies_in_room += 1
			child.initialize(self)

func initialize():
	pass

# Set neighboring rooms for entrances
func set_neighbor(neighbor_direction: Direction, neighbor_room: Room):
	match neighbor_direction:
		Direction.NORTH:
			entrance_north.set_neighbor(neighbor_room)
		Direction.SOUTH:
			entrance_south.set_neighbor(neighbor_room)
		Direction.EAST:
			entrance_east.set_neighbor(neighbor_room)
		Direction.WEST:
			entrance_west.set_neighbor(neighbor_room)

# Called when the player enters this room
func player_enter(entry_direction: Direction, player: CharacterBody2D, first_room: bool = false):
	print("✅ player_enter() called in", self.name)

	match entry_direction:
		Direction.NORTH:
			player.global_position = entrance_north.player_spawn.global_position
		Direction.SOUTH:
			player.global_position = entrance_south.player_spawn.global_position
		Direction.EAST:
			player.global_position = entrance_east.player_spawn.global_position
		Direction.WEST:
			player.global_position = entrance_west.player_spawn.global_position

	if first_room:
		player.global_position = global_position

	# Emit signal to activate enemies
	GlobalSignals.OnPlayerEnterRoom.emit(self)

	# Door control
	if enemies_in_room > 0 and not doors_always_open:
		close_doors()
	else:
		open_doors()

# Called when an enemy is defeated
func _on_defeat_enemy(enemy):
	# Only consider enemies that belong to this room
	if enemy.room != self:
		return

	enemies_in_room -= 1
	print("Enemies left in room:", enemies_in_room)

	# After the first enemy is defeated, make all Door_Shut colliders passable
	if not force_doors_open:
		force_doors_open = true
		print("Making all Door_Shut colliders passable!")

		for room in get_tree().get_nodes_in_group("Room"):
			for entrance in [room.entrance_north, room.entrance_south, room.entrance_east, room.entrance_west]:
				entrance.make_door_shut_passable()

	# Open doors of this room if all enemies are cleared
	if enemies_in_room <= 0:
		print("Room cleared, opening doors!")
		open_doors()

# Open all entrances
func open_doors():
	entrance_north.open_door.call_deferred()
	entrance_south.open_door.call_deferred()
	entrance_east.open_door.call_deferred()
	entrance_west.open_door.call_deferred()

# Close all entrances
func close_doors():
	entrance_north.close_door.call_deferred()
	entrance_south.close_door.call_deferred()
	entrance_east.close_door.call_deferred()
	entrance_west.close_door.call_deferred()
