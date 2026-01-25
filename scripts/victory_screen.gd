extends CanvasLayer

@onready var count_label = $Control/CenterContainer/PanelContainer/VBoxContainer/CountLabel
@onready var menu_button = $Control/CenterContainer/PanelContainer/VBoxContainer/MenuButton

func _ready():
	# Берем данные из LevelManager
	var killed = LevelManager.zombies_killed
	var total = LevelManager.total_zombies
	
	# Проверяем чтобы не было деления на 0
	if total <= 0:
		total = 1
	
	# Показываем правильный текст
	count_label.text = "Убито зомби: " + str(killed) + " из " + str(total)
	
	# Настраиваем кнопку
	menu_button.pressed.connect(_on_menu_pressed)
	process_mode = Node.PROCESS_MODE_ALWAYS
	menu_button.process_mode = Node.PROCESS_MODE_ALWAYS

func _on_menu_pressed():
	queue_free()
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
