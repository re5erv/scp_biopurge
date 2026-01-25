extends CanvasLayer

@onready var control_node = $Control
@onready var resume_button = $Control/CenterContainer/PanelContainer/VBoxContainer/Button
@onready var main_menu_button = $Control/CenterContainer/PanelContainer/VBoxContainer/Button2

func _ready():
	print("PauseMenu загружен")
	control_node.hide()
	
	# Устанавливаем процесс-мод на Always, чтобы кнопки работали на паузе
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	if resume_button:
		resume_button.pressed.connect(_on_resume_pressed)
		# Кнопкам тоже ставим Always
		resume_button.process_mode = Node.PROCESS_MODE_ALWAYS
	
	if main_menu_button:
		main_menu_button.pressed.connect(_on_main_menu_pressed)
		main_menu_button.process_mode = Node.PROCESS_MODE_ALWAYS

func show_pause():
	print("Показываем меню паузы")
	control_node.show()
	get_tree().paused = true

func hide_pause():
	print("Скрываем меню паузы")
	control_node.hide()
	get_tree().paused = false

func _on_resume_pressed():
	print("Нажата кнопка Продолжить")
	hide_pause()

func _on_main_menu_pressed():
	print("Нажата кнопка Главное меню")
	# Сначала скрываем меню и снимаем паузу
	hide_pause()
	# Потом переходим
	get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")

# Этот метод тоже должен работать на паузе
func _input(event):
	if control_node.visible and event.is_action_pressed("pause"):
		print("ESC нажат в меню паузы")
		_on_resume_pressed()
