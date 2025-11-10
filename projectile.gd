extends Area2D
class_name Projectile

@export var base_speed: float = 100
var owner_character: CharacterBody2D

func _process(delta):
	#translate(-transform.y * base_speed * delta)
	global_position += Vector2.RIGHT.rotated(rotation) * base_speed * delta



func _on_body_entered(body):
	if body == owner_character:
		return
	if body.has_method("take_damage"):
		body.take_damage(1)
	queue_free()

func _on_timer_timeout():
	queue_free()
