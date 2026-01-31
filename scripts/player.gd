extends CharacterBody2D

const SPEED = 100.0
const JUMP_VELOCITY = -300.0
const CLIMB_SPEED = 100.0

@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_head = $CollisionHead
@onready var head_ray = $HeadRayCast2D
@onready var shoot_sound = $ShootSound
@onready var flash_l = $FlashL
@onready var flash_r = $FlashR
@onready var death_sound = $DeathSound

var is_crouching = false
var can_shoot = true
var is_shooting = false
var on_ladder = false
var is_climbing = false

# Сцена меню паузы
var pause_menu_scene = preload("res://scenes/PauseMenu.tscn")

func _ready():
	add_to_group("player")
	
	# Ждем один кадр и создаем меню паузы
	await get_tree().process_frame
	create_pause_menu()

func create_pause_menu():
	# Проверяем, нет ли уже меню паузы в этой сцене
	if get_parent().has_node("PauseMenu"):
		print("Меню паузы уже есть в сцене")
		return
	
	# Создаем новое меню для этой сцены
	var pause_menu = pause_menu_scene.instantiate()
	pause_menu.name = "PauseMenu"
	get_parent().add_child(pause_menu)
	print("Создано меню паузы")

func _physics_process(delta: float) -> void:
	# Если игра на паузе - ничего не делаем
	if get_tree().paused:
		return
	
	check_ladders()
	handle_climbing()
	handle_jump()
	handle_shoot()
	handle_movement(delta)
	handle_animations()
	move_and_slide()

func check_ladders():
	on_ladder = false
	var ladders = get_tree().get_nodes_in_group("ladder")
	for ladder in ladders:
		if ladder.player_inside:
			on_ladder = true
			break

func handle_climbing():
	if on_ladder:
		var climb_up = Input.is_action_pressed("jump")
		var climb_down = Input.is_action_pressed("down")
		
		if climb_up:
			velocity.y = -CLIMB_SPEED
			is_climbing = true
		elif climb_down:
			velocity.y = CLIMB_SPEED
			is_climbing = true
		else:
			velocity.y = 0
			is_climbing = false
	else:
		is_climbing = false

func handle_jump():
	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crouching and not on_ladder:
		velocity.y = JUMP_VELOCITY

func handle_shoot():
	if Input.is_action_just_pressed("shoot") and can_shoot and not is_crouching and not is_climbing:
		can_shoot = false
		is_shooting = true
		
		var shoot_right = !animated_sprite.flip_h
		create_muzzle_flash(shoot_right)
		$ShootSound.play()

		# Звук прострела двери (только если дверь спереди и на примерно той же высоте)
		var doors = get_tree().get_nodes_in_group("door")
		var player_facing = 1 if !animated_sprite.flip_h else -1
		
		var door_hit = false  # Флаг, чтобы знать, попали ли мы хоть в одну дверь
		
		for door in doors:
			var distance = global_position.distance_to(door.global_position)
			if distance < 100:
				# Проверяем направление по горизонтали
				var door_direction = sign(door.global_position.x - global_position.x)
				
				# Проверяем разницу по высоте
				var height_difference = abs(door.global_position.y - global_position.y)
				var max_height_difference = 20
				
				# Дверь должна быть спереди И примерно на той же высоте
				if door_direction == player_facing and height_difference < max_height_difference:
					# Пробуем показать отверстие от пули
					if door.show_bullet_hole():  # Метод должен возвращать true, если отверстие было показано
						door_hit = true
						print("Попал в дверь!")
					# НЕ прерываем цикл - проверяем все двери!
		
		# Если попали хоть в одну дверь, играем звук
		if door_hit:
			await get_tree().create_timer(0.05).timeout
			$DoorShootSound.play()
		
		animated_sprite.play("shoot")
		await get_tree().create_timer(0.2).timeout
		is_shooting = false
		
		# То же самое для врагов - проверяем всех
		var enemies = get_tree().get_nodes_in_group("enemy")
		for enemy in enemies:
			if global_position.distance_to(enemy.global_position) < 100:
				var enemy_direction = sign(enemy.global_position.x - global_position.x)
				var enemy_height_difference = abs(enemy.global_position.y - global_position.y)
				var max_enemy_height_difference = 10
				
				if enemy_direction == player_facing and enemy_height_difference < max_enemy_height_difference:
					if enemy.has_method("die"):
						enemy.die()
					else:
						enemy.queue_free()
					# Не прерываем - можно убить несколько врагов одним выстрелом!
		
		await get_tree().create_timer(0.3).timeout
		can_shoot = true

func handle_movement(delta):
	if not is_on_floor() and not on_ladder:
		velocity += get_gravity() * delta

	if Input.is_action_pressed("down") and is_on_floor() and not on_ladder:
		is_crouching = true
	elif Input.is_action_just_released("down") or not head_ray.is_colliding():
		if not head_ray.is_colliding():
			is_crouching = false

	var direction = Input.get_axis("move_left", "move_right")
	
	if direction and not is_crouching and not is_climbing:
		velocity.x = direction * SPEED
		if direction < 0:
			animated_sprite.flip_h = true
		if direction > 0:
			animated_sprite.flip_h = false
	elif direction and is_crouching:
		velocity.x = direction * SPEED * 0.5
		if direction < 0:
			animated_sprite.flip_h = true
		if direction > 0:
			animated_sprite.flip_h = false
	else:
		velocity.x = lerp(velocity.x, 0.0, 15.0 * delta)
	
	if direction != 0 and not is_climbing:
		$ShootRay.target_position.x = 100 if direction > 0 else -100

func handle_animations():
	if is_climbing:
		animated_sprite.play("climb")
		collision_head.disabled = false
		return
	
	if is_on_floor():
		if is_crouching:
			collision_head.disabled = true
			if Input.get_axis("move_left", "move_right") == 0:
				animated_sprite.play("downidle")
			else:
				animated_sprite.play("downwalk")
		else:
			collision_head.disabled = false
			if Input.get_axis("move_left", "move_right") == 0 and not is_shooting:
				animated_sprite.play("idle")
			elif not is_shooting:
				animated_sprite.play("run")
	else:
		if not is_shooting:
			animated_sprite.play("jump")
		collision_head.disabled = false

var is_dead = false  # ← Добавь эту переменную


func play_death():
	if is_dead:  # ← Уже мертв?
		return
	
	is_dead = true  # ← Отмечаем смерть
	
	death_sound.play()
	animated_sprite.play("death")
	set_physics_process(false)
	
	# Сбрасываем LevelManager
	if LevelManager and LevelManager.has_method("reset_level"):
		LevelManager.reset_level()
	
	# Ждем 2 секунды и рестартим
	await get_tree().create_timer(2.0).timeout
	
	# Сбрасываем флаг смерти при рестарте
	is_dead = false
	get_tree().reload_current_scene()

func create_muzzle_flash(shoot_right: bool):
	shoot_sound.play()
	if shoot_right:
		flash_r.visible = true
		await get_tree().create_timer(0.1).timeout
		flash_r.visible = false
	else:
		flash_l.visible = true
		await get_tree().create_timer(0.1).timeout
		flash_l.visible = false

# Обработка паузы
func _input(event):
	if event.is_action_pressed("pause"):
		# Ищем меню паузы в текущей сцене
		var pause_menu = get_parent().get_node_or_null("PauseMenu")
		
		if pause_menu:
			# Переключаем паузу
			if get_tree().paused:
				# Если уже на паузе - продолжаем
				pause_menu.hide_pause()
			else:
				# Если не на паузе - ставим паузу
				pause_menu.show_pause()
		else:
			# Если меню не найдено - создаем
			print("Меню паузы не найдено, создаем...")
			create_pause_menu()
