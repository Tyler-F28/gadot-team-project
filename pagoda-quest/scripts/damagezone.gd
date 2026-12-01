extends Area2D

@export var damage_amount: int = 1 # Changed from 25 since the character only has 5 max_health

func _on_body_entered(body: Node2D) -> void:
	# Check if the body has the take_damage method
	if body.has_method("take_damage"):
		body.take_damage(damage_amount)
		# Disable collision monitoring so it doesn't hit twice
		set_deferred("monitoring", false)
