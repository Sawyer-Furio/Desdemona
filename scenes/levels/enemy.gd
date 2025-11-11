# Enemy.gd
extends CharacterBody2D
class_name Enemy

# --- Stats ---
@export var cur_hp: int = 4
@export var max_hp: int = 4
@export var move_speed: float = 20
@export var attack_damage: int = 1
@export var attack_range: float = 50 # Adjust to your scale
@export var attack_rate: float = 0.5 # Seconds between attacks

var last_attack_time: float = 0

# --- Nodes ---
@onready var sprite: Sprite2D = $Sprite2D

# --- State ---
var room: Room
var is_active: bool = false
var player: CharacterBody2D
var player_direction: Vector2
var player_distance: float

func _ready():
	# Add this enemy to the "Enemy" group
	add_to_group("Enemy")

	# Find the player by group
	player = get_tree().get_first_node_in_group("Player")

	# Connect to room enter signal
	#if GlobalSignals.has_signal("OnPlayerEnterRoom"):
		#GlobalSignals.OnPlayerEnterRoom.connect(_on_player_enter_room)

func initialize(in_room: Room, room_trigger: Area2D):
	is_active = false
	room = in_room

	# Connect to the room trigger
	var cb = Callable(self, "_on_player_enter_room")
	if not room_trigger.is_connected("body_entered", cb):
		room_trigger.connect("body_entered", cb)



func _on_player_enter_room(body: Node2D) -> void:
	# Only activate if this is the player entering
	if not body.is_in_group("Player"):
		return

	is_active = true
	player = body
	print("Enemy activated in room:", room.name)



func _physics_process(delta: float) -> void:
	if not is_inside_tree() or not is_active or not player:
		return

	# --- Calculate direction and distance ---
	player_direction = global_position.direction_to(player.global_position)
	player_distance = global_position.distance_to(player.global_position)

	# --- Flip sprite based on direction ---
	sprite.flip_h = player_direction.x < 0

	# --- Attack if in range ---
	if player_distance < attack_range:
		_try_attack()

	# --- Move towards player ---
	velocity = player_direction * move_speed
	move_and_slide()

# --- Attack player ---
func _try_attack() -> void:
	var current_time = Time.get_unix_time_from_system()
	if current_time - last_attack_time < attack_rate:
		return
	last_attack_time = current_time

	if player:
		if "take_damage" in player:
			player.take_damage(attack_damage)

# --- Take damage ---
func take_damage(amount: int) -> void:
	cur_hp -= amount
	_damage_flash()
	if cur_hp <= 0:
		die()

# --- Die ---
func die() -> void:
	if GlobalSignals.has_signal("OnDefeatEnemy"):
		GlobalSignals.OnDefeatEnemy.emit(self)
	queue_free()

# --- Flash effect when damaged ---
func _damage_flash() -> void:
	visible = false
	await get_tree().create_timer(0.07).timeout
	visible = true
