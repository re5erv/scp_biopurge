extends CharacterBody2D

const SPEED = 100.0
const JUMP_VELOCITY = -300.0
@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_head = $CollisionHead
@onready var head_ray = $HeadRayCast2D
@onready var shoot_sound = $ShootSound

var is_crouching = false
var can_shoot = true
var is_shooting = false

func _physics_process(delta: float) -> void:
	if Input.is_action_just_pressed("shoot") and can_shoot and not is_crouching:
		can_shoot = false
		is_shooting = true
		
		var shoot_right = !animated_sprite.flip_h
		create_muzzle_flash(shoot_right)
		
		animated_sprite.play("shoot")
		await get_tree().create_timer(0.2).timeout
		is_shooting = false
		
		var enemies = get_tree().get_nodes_in_group("enemy")
		for enemy in enemies:
			if global_position.distance_to(enemy.global_position) < 100:
				if enemy.has_method("die"):
					enemy.die()
				else:
					enemy.queue_free()
				break
		
		await get_tree().create_timer(0.8).timeout
		can_shoot = true
	
	if not is_on_floor():
		velocity += get_gravity() * delta

	if Input.is_action_pressed("down") and is_on_floor():
		is_crouching = true
	
	elif Input.is_action_just_released("down") or not head_ray.is_colliding():
		if not head_ray.is_colliding():
			is_crouching = false

	if Input.is_action_just_pressed("jump") and is_on_floor() and not is_crouching:
		velocity.y = JUMP_VELOCITY

	var direction = Input.get_axis("move_left", "move_right")
	
	if direction and not is_crouching:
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
	
	if direction != 0:
		$ShootRay.target_position.x = 150 if direction > 0 else -150

	if is_on_floor():
		if is_crouching:
			collision_head.disabled = true
			if direction == 0:
				animated_sprite.play("downidle")
			else:
				animated_sprite.play("downwalk")
		else:
			collision_head.disabled = false
			if direction == 0 and not is_shooting:
				animated_sprite.play("idle")
			elif not is_shooting:
				animated_sprite.play("run")
	else:
		if not is_shooting:
			animated_sprite.play("jump")
		collision_head.disabled = false

	move_and_slide()

@onready var flash_l = $FlashL
@onready var flash_r = $FlashR

func play_death():
	animated_sprite.play("death")
	set_physics_process(false)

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
