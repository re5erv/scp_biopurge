extends Node

var levels = {
	"main": 5,
	"level1": 21,
	"level2": 20,
	"level3": 6,
	"level4": 4,
	"level5": 3,
}

var current_level = ""
var total_zombies = 0  # ← Начинаем с 0!
var zombies_killed = 0
var level_active = false  # Флаг активности уровня

# Начать уровень
func start_level(level_name: String):
	current_level = level_name
	total_zombies = levels.get(level_name, 5)
	zombies_killed = 0
	level_active = true  # ← Уровень активен
	print("Уровень начат: ", level_name, ", зомби: ", total_zombies)

# Зомби убит
func zombie_killed():
	if not level_active:  # ← Проверяем активен ли уровень
		print("Уровень не активен, убийство не считается")
		return
	
	if total_zombies <= 0:
		print("Нет зомби для убийства")
		return
	
	zombies_killed += 1
	print("Зомби убит: ", zombies_killed, "/", total_zombies)
	
	if zombies_killed >= total_zombies:
		level_completed()

# Уровень пройден
func level_completed():
	if not level_active:
		return
	
	print("=== УРОВЕНЬ ПРОЙДЕН! ===")
	level_active = false  # ← Уровень завершен
	
	# Показываем экран победы если он есть
	if ResourceLoader.exists("res://scenes/VictoryScreen.tscn"):
		var victory_scene = load("res://scenes/VictoryScreen.tscn")
		var victory_screen = victory_scene.instantiate()
		get_tree().root.add_child(victory_screen)
	else:
		print("VictoryScreen не найден")

# Сбросить уровень (при смерти игрока)
func reset_level():
	if not level_active:  # ← Уже сброшен?
		return
	
	print("Сброс уровня из-за смерти игрока")
	zombies_killed = 0
	# level_active остаётся true - уровень продолжается после рестарта
	# total_zombies НЕ сбрасываем - количество зомби то же самое
