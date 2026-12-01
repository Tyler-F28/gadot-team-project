extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if body.has_method("collect_silver_sword"):
		body.collect_silver_sword()

		var game_manager = get_tree().get_first_node_in_group("game_manager")

		if game_manager:
			game_manager.add_point(100)

		queue_free()
