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

@export var activate_enemies_on_start: bool = false  # NEW

func _ready():
	add_to_group("Room")

	var detector = get_node_or_null("PlayerDetector")
	if detector == null:
		push_error("❌ PlayerDetector not found in room: " + name)
		return

	if not detector.is_connected("body_entered", Callable(self, "_on_player_detector_body_entered")):
		detector.body_entered.connect(_on_player_detector_body_entered)

	for child in get_children():
		if child is Enemy:
			child.initialize(self, detector)

	if GlobalSignals.has_signal("OnDefeatEnemy"):
		GlobalSignals.OnDefeatEnemy.connect(_on_defeat_enemy)

	# Force PlayerDetector to detect player if already overlapping
	detector.call_deferred("set_monitoring", false)
	detector.call_deferred("set_monitoring", true)

	# ✅ New: immediately activate all enemies if this room should start active
	if activate_enemies_on_start:
		for child in get_children():
			if child is Enemy:
				child._on_player_enter_room(get_tree().get_first_node_in_group("Player"))


func initialize():
	# Placeholder for custom initialization if needed
	pass

# Set neighboring rooms for entrances
func set_neighbor(neighbor_direction: Direction, neighbor_room: Room) -> void:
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
func player_enter(entry_direction: Direction, player: CharacterBody2D, first_room: bool = false) -> void:
	print("✅ player_enter() called in", self.name)

	# Position player
	match entry_direction:
		Direction.NORTH: player.global_position = entrance_north.player_spawn.global_position
		Direction.SOUTH: player.global_position = entrance_south.player_spawn.global_position
		Direction.EAST:  player.global_position = entrance_east.player_spawn.global_position
		Direction.WEST:  player.global_position = entrance_west.player_spawn.global_position

	if first_room:
		player.global_position = global_position

	# ✅ Activate all enemies directly
	for child in get_children():
		if child is Enemy:
			child._on_player_enter_room(player)

	# Door control
	if enemies_in_room > 0 and not doors_always_open:
		close_doors()
	else:
		open_doors()

# Called when an enemy is defeated
func _on_defeat_enemy(enemy: Enemy) -> void:
	# Only consider enemies in this room
	if enemy.room != self:
		return

	enemies_in_room -= 1
	print("Enemies left in room:", enemies_in_room)

	# Make all Door_Shut colliders passable after first defeat
	if not force_doors_open:
		force_doors_open = true
		print("Making all Door_Shut colliders passable!")
		for room in get_tree().get_nodes_in_group("Room"):
			for entrance in [room.entrance_north, room.entrance_south, room.entrance_east, room.entrance_west]:
				entrance.make_door_shut_passable()

	# Open doors if all enemies are cleared
	if enemies_in_room <= 0:
		print("Room cleared, opening doors!")
		open_doors()

# Open all entrances
func open_doors() -> void:
	entrance_north.open_door.call_deferred()
	entrance_south.open_door.call_deferred()
	entrance_east.open_door.call_deferred()
	entrance_west.open_door.call_deferred()

# Close all entrances
func close_doors() -> void:
	entrance_north.close_door.call_deferred()
	entrance_south.close_door.call_deferred()
	entrance_east.close_door.call_deferred()
	entrance_west.close_door.call_deferred()

# Called when something enters the PlayerDetector area
func _on_player_detector_body_entered(body: Node2D) -> void:
	if not body.is_in_group("Player"):
		return

	print("✅ Player entered room:", name)

	# Tell enemies to react
	for child in get_children():
		if child is Enemy:
			child._on_player_enter_room(body)

	# Door logic
	if enemies_in_room > 0 and not doors_always_open:
		close_doors()
	else:
		open_doors()
func activate_all_enemies_in_scene():
	for room in get_tree().get_nodes_in_group("Room"):
		for child in room.get_children():
			if child is Enemy:
				child._on_player_enter_room(get_tree().get_first_node_in_group("Player"))
