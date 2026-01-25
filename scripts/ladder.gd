extends Area2D

@onready var sprite = $Sprite2D
var player_inside = false

func _ready():
	add_to_group("ladder")
	

func _on_body_entered(body):
	
	
	# ИГНОРИРУЕМ TileMap
	if body is TileMapLayer or body.name.contains("TileMapLayer"):
		return
	
	if body.is_in_group("player") or body.name == "Player":
		player_inside = true
		
		
func _on_body_exited(body):
	
	if body.is_in_group("player"):
		player_inside = false
		
