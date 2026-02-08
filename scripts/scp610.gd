extends Node2D

const SPEED = 40
var direction = 1
var hits_needed = 2 
var current_hits = 0

@onready var ray_cast_right = $RayCastRight
@onready var ray_cast_left = $RayCastLeft
@onready var animated_sprite = $AnimatedSprite2D
@onready var killzone = $Killzone
@onready var death_sound = $DeathSound

func _ready():
	add_to_group("enemy")
	killzone.add_to_group("enemy")

func _process(_delta: float) -> void:
	if current_hits >= hits_needed:
		return  # Уже мёртв
	
	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite.flip_h = true
	if ray_cast_left.is_colliding():
		direction = 1
		animated_sprite.flip_h = false
	
	position.x += direction * SPEED * _delta

func die():
	current_hits += 1
	if current_hits < hits_needed:
		
		#animated_sprite.play("hit")
		death_sound.play()
		
		print(current_hits)
		print("нада:", hits_needed)
		return
	# Второй удар - смерть
	if current_hits == hits_needed:
		current_hits += 1
		direction = 0
		LevelManager.zombie_killed()
		print("ало вроде килзону удаляю наверное")
		if killzone:
			killzone.queue_free()
			print("удаляю килзону")
		
		death_sound.play()
		animated_sprite.play("death")
		return
