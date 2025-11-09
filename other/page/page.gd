extends Area2D

func _on_body_entered(body: Node2D) -> void:
	if (body.is_in_group("buddy") or body.is_in_group("house")) and multiplayer.is_server():
		get_tree().current_scene._page_collected.rpc()
