extends Area2D

func _ready():
	
	body_entered.connect(_on_entity_entered)   # Для PhysicsBody2D (игрок)
	area_entered.connect(_on_entity_entered)   # Для Area2D (зомби)
	
func _on_entity_entered(entity: Node) -> void:
	
	print("Тесла убивает: ", entity.name, " (тип: ", entity.get_class(), ")")
	
	
	if entity.has_method("play_death"):
		entity.play_death()
	elif entity.get_parent().has_method("die"):
		entity.get_parent().die()
	# нет специальных методов - просто удаляем
	else:
		entity.queue_free()
