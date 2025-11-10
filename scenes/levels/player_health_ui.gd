extends GridContainer

var full_heart: Texture2D = preload("res://Godot Roguelike - Assets/Sprites/Items/heart_full.tres")
var empty_heart: Texture2D = preload("res://Godot Roguelike - Assets/Sprites/Items/heart_empty.tres")
var heart_icons: Array[TextureRect] = []

func _ready() -> void:
	for child in get_children():
		if child is TextureRect:
			heart_icons.append(child)

	# Connect signal after UI is ready
	GlobalSignals.OnPlayerUpdateHealth.connect(_update_ui)

func _update_ui(cur_hp: int, max_hp: int) -> void:
	for i in range(len(heart_icons)):
		if i >= max_hp:
			heart_icons[i].visible = false
			continue

		heart_icons[i].visible = true
		if i < cur_hp:
			heart_icons[i].texture = full_heart
		else:
			heart_icons[i].texture = empty_heart
