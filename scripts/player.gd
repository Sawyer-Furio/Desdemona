extends CharacterBody2D

# --- Movement ---
@export var move_speed: float = 50
@onready var sprite: Sprite2D = $Sprite2D
@onready var weapon_origin: Node2D = $Weapon
@onready var muzzle: Node2D = $Weapon/Muzzle

# --- Shooting ---
@export var shoot_rate: float = 0.4  # seconds between shots
var last_shoot_time: float = 0
@export var projectile_scene: PackedScene = preload("res://scenes/levels/projectile.tscn")


@export var cur_hp : int = 8
@export var max_hp : int = 8

func _ready():
	GlobalSignals.OnPlayerUpdateHealth.emit.call_deferred(cur_hp, max_hp)

# --- Movement Handling ---
func _physics_process(delta):
	var move_input: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = move_input * move_speed
	move_and_slide()


# --- Weapon Aiming & Shooting ---
func _process(delta):
	# Aim weapon towards mouse
	var mouse_pos: Vector2 = get_global_mouse_position()
	var mouse_dir: Vector2 = (mouse_pos - global_position).normalized()
	
	weapon_origin.rotation_degrees = rad_to_deg(mouse_dir.angle()) + 90
	sprite.flip_h = mouse_dir.x < 0
	
	# Shooting input
	if Input.is_action_pressed("attack"):
		if Time.get_unix_time_from_system() - last_shoot_time > shoot_rate:
			_shoot()


func _shoot():
	last_shoot_time = Time.get_unix_time_from_system()
	
	var proj = projectile_scene.instantiate() as Projectile
	
	# ✅ Add projectile to the same scene (so coordinates line up correctly)
	get_tree().current_scene.add_child(proj)
	
	# ✅ Set position and rotation relative to the weapon
	proj.global_position = muzzle.global_position
	proj.rotation = weapon_origin.global_rotation
	
	# ✅ Assign the shooter to avoid self-hit
	proj.owner_character = self


# --- Damage Handling ---
func take_damage(amount: int):
	cur_hp -= amount
	_damage_flash()
	GlobalSignals.OnPlayerUpdateHealth.emit(cur_hp, max_hp)
	if cur_hp <= 0:
		die()

func heal(amount: int):
	cur_hp += amount
	if cur_hp > max_hp:
		cur_hp = max_hp
	GlobalSignals.OnPlayerUpdateHealth.emit(cur_hp, max_hp)

func die():
	# Example: emit a global signal or reload the level
	GlobalSignals.OnPlayerUpdateHealth.emit(0, max_hp)
	print("Player has died!")
	
	# Optional: restart the game or show a game over screen
	
	get_tree().change_scene_to_file("res://Scenes/menu.tscn")

	


func _damage_flash():
	visible = false
	await get_tree().create_timer(0.07).timeout
	visible = true
