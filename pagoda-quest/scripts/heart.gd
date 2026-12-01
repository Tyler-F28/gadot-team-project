extends Area2D

func _on_body_entered(body):
	if body.has_method("collect_heart"):
		body.collect_heart()
		queue_free()
