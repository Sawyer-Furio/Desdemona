extends Area2D
class_name Projectile

@export var base_speed: float = 100
var owner_character: CharacterBody2D

func _process(delta):
	#translate(-transform.y * base_speed * delta)
	global_position += Vector2.RIGHT.rotated(rotation) * base_speed * delta
	var enemies = get_tree().get_nodes_in_group("Enemy")
	for enemy in enemies:
		if global_position.distance_to(enemy.global_position) < 150:  # or use sprite radius
			print("Projectile hit enemy:", enemy)
			enemy.take_damage(1)
			queue_free()


func _on_body_entered(body):
	print("Projectile collided with:", body)
	if body == owner_character:
		return
	if body.has_method("take_damage"):
		print("Enemy detected by projectile:", body)
		body.take_damage(1)
	queue_free()

func _on_timer_timeout():
	queue_free()
