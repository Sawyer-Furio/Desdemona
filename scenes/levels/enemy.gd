# Enemy.gd
extends CharacterBody2D
class_name Enemy

# --- Stats ---
@export var cur_hp: int = 4
@export var max_hp: int = 4
@export var move_speed: float = 20
@export var attack_damage: int = 1
@export var attack_range: float = 50  # Adjust to your scale
@export var attack_rate: float = 0.5  # Time in seconds between attacks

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
	GlobalSignals.OnPlayerEnterRoom.connect(_on_player_enter_room)

	# DEBUG: Force active for testing
	# is_active = true

func initialize(in_room: Room):
	is_active = false
	room = in_room

func _on_player_enter_room(player_room: Room):
	print("Enemy received room signal:", player_room)
	is_active = player_room == room

func _physics_process(delta):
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
func _try_attack():
	if Time.get_unix_time_from_system() - last_attack_time < attack_rate:
		return

	last_attack_time = Time.get_unix_time_from_system()

	if player:
		player.take_damage(attack_damage)

# --- Take damage ---
func take_damage(amount: int):
	cur_hp -= amount
	_damage_flash()

	if cur_hp <= 0:
		die()

func die():
	GlobalSignals.OnDefeatEnemy.emit(self)
	queue_free()

# --- Flash effect when damaged ---
func _damage_flash() -> void:
	visible = false
	await get_tree().create_timer(0.07).timeout
	visible = true
