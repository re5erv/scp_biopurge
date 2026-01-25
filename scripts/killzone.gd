extends Area2D

func _on_body_entered(body: Node2D) -> void:
	# Просто сообщаем игроку что он умер
	if body.has_method("play_death"):
		body.play_death()
	# Больше ничего - игрок сам перезагрузит сцену
