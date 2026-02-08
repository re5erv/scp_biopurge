extends Node

# ===== НАСТРОЙКИ УРОВНЕЙ =====
var levels = {
	"main": 5,
	"level1": 21,
	"level2": 20,
	"level3": 19,
	"level4": 10,
	"level5": 14,
}

var current_level = ""
var total_zombies = 0
var zombies_killed = 0
var level_active = false

# ===== МОБИЛЬНЫЕ КНОПКИ =====
var FORCE_MOBILE_MODE = false  # ← МЕНЯЙ ЗДЕСЬ!
var mobile_controls = null

# ===== СОСТОЯНИЯ =====
enum GameState { MENU, PLAYING, PAUSED, VICTORY }
var current_state = GameState.MENU

func _ready():
	YandexSDK.init_game()
	YandexSDK.show_interstitial_ad()
	YandexSDK.lang
	print("LevelManager готов")

# ===== УПРАВЛЕНИЕ СОСТОЯНИЕМ И КНОПКАМИ =====
func set_game_state(new_state: GameState):
	current_state = new_state
	update_mobile_controls_visibility()

func update_mobile_controls_visibility():
	if not mobile_controls:
		return
	
	match current_state:
		GameState.PLAYING:
			# В игре - показываем кнопки
			mobile_controls.visible = true
		
		GameState.MENU, GameState.PAUSED, GameState.VICTORY:
			# В меню/паузе/победе - скрываем кнопки
			mobile_controls.visible = false

# ===== ОСНОВНЫЕ ФУНКЦИИ =====
func start_level(level_name: String):
	current_level = level_name
	total_zombies = levels.get(level_name, 5)
	zombies_killed = 0
	level_active = true
	
	# Меняем состояние на PLAYING
	set_game_state(GameState.PLAYING)
	
	print("Уровень начат: ", level_name)
	
	# Загружаем мобильные кнопки если нужно
	if FORCE_MOBILE_MODE and not mobile_controls:
		load_mobile_controls()

func load_mobile_controls():
	if not FORCE_MOBILE_MODE:
		return
	
	if mobile_controls:
		return
	
	print("Загружаем мобильные кнопки...")
	
	var mobile_scene = load("res://scenes/MobileControls.tscn")
	if not mobile_scene:
		print("❌ MobileControls.tscn не найден!")
		return
	
	mobile_controls = mobile_scene.instantiate()
	
	# Добавляем в корень
	get_tree().root.add_child(mobile_controls)
	
	print("✅ Мобильные кнопки загружены")
	
	# Устанавливаем видимость по текущему состоянию
	update_mobile_controls_visibility()

func zombie_killed():
	if not level_active:
		return
	
	if total_zombies <= 0:
		return
	
	zombies_killed += 1
	
	if zombies_killed >= total_zombies:
		level_completed()

func level_completed():
	if not level_active:
		return
	
	print("=== УРОВЕНЬ ПРОЙДЕН! ===")
	level_active = false
	
	# Меняем состояние на VICTORY
	set_game_state(GameState.VICTORY)
	
	# Экран победы
	if ResourceLoader.exists("res://scenes/VictoryScreen.tscn"):
		var victory_scene = load("res://scenes/VictoryScreen.tscn")
		var victory_screen = victory_scene.instantiate()
		get_tree().root.add_child(victory_screen)

func reset_level():
	if not level_active:
		return
	
	print("Сброс уровня")
	zombies_killed = 0

# ===== ФУНКЦИИ ДЛЯ УПРАВЛЕНИЯ ПАУЗОЙ =====
func pause_game():
	print("Игра на паузе")
	set_game_state(GameState.PAUSED)

func resume_game():
	print("Игра продолжена")
	set_game_state(GameState.PLAYING)

# ===== ФУНКЦИИ ДЛЯ МЕНЮ =====
func go_to_main_menu():
	print("Переход в главное меню")
	
	# Меняем состояние на MENU
	set_game_state(GameState.MENU)
	
	# Удаляем кнопки при переходе в меню
	if mobile_controls:
		mobile_controls.queue_free()
		mobile_controls = null
		print("Кнопки удалены")

# ===== ПРОСТЫЕ МЕТОДЫ ДЛЯ ВЫЗОВА ИЗ ДРУГИХ СКРИПТОВ =====
func is_in_game() -> bool:
	return current_state == GameState.PLAYING

# Вызывай когда открываешь меню паузы
func open_pause_menu():
	pause_game()

# Вызывай когда закрываешь меню паузы  
func close_pause_menu():
	resume_game()

# Быстрая функция для переключения паузы
func toggle_pause():
	if current_state == GameState.PAUSED:
		close_pause_menu()
	else:
		open_pause_menu()
