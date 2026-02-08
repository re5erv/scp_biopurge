extends Node2D
class_name SimpleTesla

@export var interval: float = 1.0
@export var duration: float = 0.5
@onready var Grsound = $Ground
@onready var Shsound = $Shock
@onready var kill_zone: Area2D = $Killzone
@onready var lightning: Sprite2D = $Light

func _ready():
	# Изначально выключено
	kill_zone.monitoring = false
	if lightning:
		lightning.visible = false
	
	# Запускаем цикл
	_start_cycle()

func _start_cycle():
	# Бесконечный цикл с проверкой на существование
	while is_inside_tree():  # Проверяем, что объект еще в сцене
		# Ждем интервал с проверкой
		await _wait_with_check(interval)
		if not is_inside_tree():
			return  # Если объект удален, выходим
		
		# ВКЛЮЧАЕМ monitoring
		kill_zone.monitoring = true
		if lightning:
			lightning.visible = true
		Shsound.play()
		
		# Ждем duration с проверкой
		await _wait_with_check(duration)
		if not is_inside_tree():
			return  # Если объект удален, выходим
		
		# ВЫКЛЮЧАЕМ monitoring
		kill_zone.monitoring = false
		if lightning:
			lightning.visible = false

func _wait_with_check(time: float) -> void:
	
	var timer = get_tree().create_timer(time)
	await timer.timeout
	
