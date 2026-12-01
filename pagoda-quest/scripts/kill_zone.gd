extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("instant_kill"):
		body.instant_kill()
