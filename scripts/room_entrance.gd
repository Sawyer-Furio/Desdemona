# room_entrance.gd
class_name RoomEntrance
extends Node2D

@export var direction : int = 0  # Will reference Room.Direction

@onready var barrier : StaticBody2D = $Barrier
@onready var barrier_collider : CollisionShape2D = $Barrier/CollisionShape2D
@onready var door : Node2D = $Door
@onready var door_shut : StaticBody2D = $Door/Door_Shut
@onready var door_shut_collider : CollisionShape2D = $Door/Door_Shut/CollisionShape2D
@onready var player_spawn : Node2D = $PlayerSpawn
@onready var exit_trigger : Area2D = $ExitTrigger

var neighbor : Room

func _ready():
	exit_trigger.body_entered.connect(_on_body_entered_exit_trigger)

func _get_neighbor_entry_direction() -> int:
	if direction == Room.Direction.NORTH:
		return Room.Direction.SOUTH
	elif direction == Room.Direction.SOUTH:
		return Room.Direction.NORTH
	elif direction == Room.Direction.EAST:
		return Room.Direction.WEST
	else:
		return Room.Direction.EAST

func set_neighbor(neighbor_room : Room):
	neighbor = neighbor_room
	toggle_barrier(false)

func toggle_barrier(toggle : bool):
	barrier.visible = toggle
	barrier_collider.disabled = not toggle
	door.visible = not toggle

func open_door():
	print("open_door() called, barrier.visible =", barrier.visible)
	if barrier.visible:
		return
	door_shut.visible = false
	door_shut_collider.disabled = true


func close_door():
	if barrier.visible:
		return
	door_shut.visible = true
	door_shut_collider.disabled = false

func _on_body_entered_exit_trigger(body):
	if not body.is_in_group("Player") or neighbor == null:
		return

	# Only allow player to enter neighbor if doors are open
	if barrier.visible:
		print("Door is still closed; cannot move to neighbor yet.")
		return

	neighbor.player_enter(_get_neighbor_entry_direction(), body)

func force_open_door_for_testing():
	# Make all colliders non-blocking
	if barrier_collider:
		barrier_collider.disabled = true
	if door_shut_collider:
		door_shut_collider.disabled = true

	# Make all door visuals open
	if barrier:
		barrier.visible = false
	if door_shut:
		door_shut.visible = false

	print("FORCE OPEN DOOR: barrier_collider disabled =", barrier_collider.disabled)
	print("FORCE OPEN DOOR: door_shut_collider disabled =", door_shut_collider.disabled)
	print("FORCE OPEN DOOR: barrier.visible =", barrier.visible)
	print("FORCE OPEN DOOR: door_shut.visible =", door_shut.visible)

func make_door_shut_passable():
	# Disable the Door_Shut collider only
	if door_shut_collider:
		door_shut_collider.disabled = true

func make_passable():
	# Disable only the colliders so player can walk through
	if door_shut_collider:
		door_shut_collider.disabled = true
	if barrier_collider:
		barrier_collider.disabled = true

	# Keep visuals the same
	if barrier:
		barrier.visible = true
	if door_shut:
		door_shut.visible = true

	print("Door made passable:", self.name)
