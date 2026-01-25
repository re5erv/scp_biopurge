extends Control

@onready var play_button = $CenterContainer/PanelContainer/VBoxContainer/Play
@onready var developers_button = $CenterContainer/PanelContainer/VBoxContainer/Developers

func _ready():
	# Ждем один кадр, чтобы @onready переменные точно загрузились
	await get_tree().process_frame
	
	# ТЕПЕРЬ подключаем кнопки
	if play_button:
		play_button.pressed.connect(_on_play_pressed)
	else:
		print("ERROR: Play button is null!")
		
	if developers_button:
		developers_button.pressed.connect(_on_developers_pressed)
	else:
		print("ERROR: Developers button is null!")

func _on_play_pressed():
	print("Play button pressed!")  # Для отладки
	get_tree().change_scene_to_file("res://scenes/LevelsMenu.tscn")

func _on_developers_pressed():
	print("Developers button pressed!")  # Для отладки
	get_tree().change_scene_to_file("res://scenes/DevelopersMenu.tscn")
