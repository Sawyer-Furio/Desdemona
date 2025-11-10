extends GridContainer

# --- References ---
var room_gen : Node = null
var icons : Array[TextureRect] = []

# --- Textures ---
@onready var room_texture : Texture2D = preload("res://Godot Roguelike - Assets/Sprites/Items/minimap_room.tres")
@onready var player_room_texture : Texture2D = preload("res://Godot Roguelike - Assets/Sprites/Items/minimap_player_room.tres")

func _ready():
	# Connect to the global signal when the player enters a new room
	GlobalSignals.OnPlayerEnterRoom.connect(_on_player_enter_room)

	# Try to get the RoomGeneration node at startup
	room_gen = get_node_or_null("/root/Main/RoomGeneration")

	# Gather all TextureRect children as icons
	for child in get_children():
		if child is TextureRect:
			icons.append(child)

	# Initialize icons (no rooms shown yet)
	for icon in icons:
		icon.texture = null


func _on_player_enter_room(room : Node):
	# Lazy initialization fallback (in case _ready ran before RoomGeneration existed)
	if not room_gen:
		room_gen = get_node_or_null("/root/Main/RoomGeneration")
		if not room_gen:
			push_warning("RoomGeneration node not found.")
			return

	# Ensure we have icons and map size
	if icons.is_empty() or not room_gen.has_method("get_room_from_map"):
		push_warning("MiniMap not ready or invalid RoomGeneration reference.")
		return

	# Update the mini-map icons
	for x in range(room_gen.map_size):
		for y in range(room_gen.map_size):
			var r = room_gen.get_room_from_map(x, y)
			var i = x + y * room_gen.map_size

			if i >= icons.size():
				continue  # safety check for array bounds

			if r == null:
				icons[i].texture = null
			elif r == room:
				icons[i].texture = player_room_texture
			else:
				icons[i].texture = room_texture
