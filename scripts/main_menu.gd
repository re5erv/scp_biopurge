extends Control

@onready var play_button = $CenterContainer/PanelContainer/VBoxContainer/Play
@onready var developers_button = $CenterContainer/PanelContainer/VBoxContainer/Developers

func _ready():
	await get_tree().process_frame
	
	if play_button:
		play_button.pressed.connect(_on_play_pressed)
	else:
		print("ERROR: Play button is null!")
		
	if developers_button:
		developers_button.pressed.connect(_on_developers_pressed)
	else:
		print("ERROR: Developers button is null!")

func _on_play_pressed():
	print("Play button pressed!")
	
	# Уведомляем LevelManager что переходим в меню выбора уровней
	var level_manager = get_node_or_null("/root/LevelManager")
	if level_manager:
		# Очищаем мобильные кнопки если они есть
		level_manager.mobile_controls = null
	
	get_tree().change_scene_to_file("res://scenes/LevelsMenu.tscn")

func _on_developers_pressed():
	print("Developers button pressed!")
	get_tree().change_scene_to_file("res://scenes/DevelopersMenu.tscn")

# Новая функция для перехода в игру напрямую
func start_game_directly():
	print("Начинаем игру напрямую")
	
	# Уведомляем LevelManager
	var level_manager = get_node_or_null("/root/LevelManager")
	if level_manager:
		# Очищаем старые кнопки
		if level_manager.mobile_controls:
			level_manager.mobile_controls.queue_free()
			level_manager.mobile_controls = null
	
	# Загружаем первый уровень
	get_tree().change_scene_to_file("res://scenes/level1.tscn")
