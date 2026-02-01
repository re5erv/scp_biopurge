extends CanvasLayer

@onready var left_button = $Control/LeftB
@onready var right_button = $Control/RightB
@onready var up_button = $Control/UpB
@onready var shoot_button = $Control/ShootB
@onready var down_button = $Control/DownB
@onready var pause_button = $Control/PauseButton

func _ready():
	connect_all_buttons()

func connect_all_buttons():
	# Подключаем игровые кнопки
	if left_button:
		left_button.button_down.connect(func(): Input.action_press("move_left"))
		left_button.button_up.connect(func(): Input.action_release("move_left"))
		left_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		left_button.focus_mode = Control.FOCUS_NONE
	
	if right_button:
		right_button.button_down.connect(func(): Input.action_press("move_right"))
		right_button.button_up.connect(func(): Input.action_release("move_right"))
		right_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		right_button.focus_mode = Control.FOCUS_NONE
	
	if up_button:
		up_button.pressed.connect(func():
			Input.action_press("jump")
			await get_tree().create_timer(0.1).timeout
			Input.action_release("jump")
		)
		up_button.focus_mode = Control.FOCUS_NONE
	
	if shoot_button:
		shoot_button.pressed.connect(func():
			Input.action_press("shoot")
			await get_tree().create_timer(0.1).timeout
			Input.action_release("shoot")
		)
		shoot_button.focus_mode = Control.FOCUS_NONE
	
	if down_button:
		down_button.button_down.connect(func(): Input.action_press("down"))
		down_button.button_up.connect(func(): Input.action_release("down"))
		down_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS
		down_button.focus_mode = Control.FOCUS_NONE
	
	# Подключаем кнопку паузы ОТДЕЛЬНО
	if pause_button:
		pause_button.pressed.connect(_on_pause_button_pressed)
		pause_button.focus_mode = Control.FOCUS_NONE
		# Важно: для паузы НЕ используем Button Press режим
		pause_button.action_mode = BaseButton.ACTION_MODE_BUTTON_RELEASE

func _on_pause_button_pressed():
	# Находим меню паузы напрямую
	var pause_menu = get_tree().root.find_child("PauseMenu", true, false)
	if pause_menu and pause_menu.has_method("show_pause"):
		pause_menu.show_pause()
	else:
		# Если меню не найдено, переключаем паузу через дерево
		get_tree().paused = not get_tree().paused

func show_controls():
	visible = true

func hide_controls():
	visible = false
