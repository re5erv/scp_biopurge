extends Control

@onready var back_button = $CenterContainer/PanelContainer/VBoxContainer/MainMenu

# Массив с данными об уровнях: [имя_уровня, путь_к_сцене]
var levels = [
	["main", "res://scenes/main.tscn"],       
	["level1", "res://scenes/lvl_1.tscn"],      
	["level2", "res://scenes/lvl_2.tscn"],       
	["level3", "res://scenes/lvl_3.tscn"],       
	["level4", "res://scenes/lvl_4.tscn"],       
	["level5", "res://scenes/lvl_5.tscn"],        
	["bonus", "res://scenes/lvl_bonus.tscn"]       
]

func _ready():
	back_button.pressed.connect(_on_back_pressed)
	
	# Автоматически подключаем все кнопки уровней
	var container = $CenterContainer/PanelContainer/VBoxContainer
	
	for i in range(1, container.get_child_count()):
		var button = container.get_child(i)
		if button is Button:
			# Привязываем кнопку к соответствующему уровню
			button.pressed.connect(_on_level_button_pressed.bind(i - 1))

func _on_back_pressed():
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

func _on_level_button_pressed(level_index: int):
	# Проверяем, что индекс в пределах массива
	if level_index >= 0 and level_index < levels.size():
		var level_name = levels[level_index][0]      # Имя уровня (например "main")
		var level_scene = levels[level_index][1]     # Путь к сцене
		
		# Запускаем уровень в LevelManager
		LevelManager.start_level(level_name)
		
		# Переходим на сцену уровня
		get_tree().change_scene_to_file(level_scene)
