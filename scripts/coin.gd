extends Area2D
@onready var game_manager = %GameManager
func _on_body_entered(_body: Node2D) -> void:
	print("+1 coin")
	queue_free()
	game_manager.add_point()
