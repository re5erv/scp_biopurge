extends CharacterBody2D

const SPEED = 100.0
const JUMP_VELOCITY = -300.0
@onready var animated_sprite = $AnimatedSprite2D
@onready var collision_head = $CollisionHead
@onready var head_ray = $HeadRayCast2D

var is_crouching = false

func _physics_process(delta: float) -> void:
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

	if is_on_floor():
		if is_crouching:
			collision_head.disabled = true
			if direction == 0:
				animated_sprite.play("downidle")
			else:
				animated_sprite.play("downwalk")
		else:
			collision_head.disabled = false
			if direction == 0:
				animated_sprite.play("idle")
			else:
				animated_sprite.play("run")
	else:
		animated_sprite.play("jump")
		collision_head.disabled = false

	move_and_slide()
