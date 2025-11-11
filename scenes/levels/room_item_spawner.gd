extends Node2D
@export var item_scenes : Array[PackedScene]

func _ready():
	randomize()
	var item = item_scenes[randi_range(0, item_scenes.size() - 1)].instantiate()
	item.position = Vector2(400, 300)  # fixed test position
	add_child(item)
	print("Item added at ", item.position)
