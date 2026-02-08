extends Node2D

const SPEED = 60
var direction = 1
var is_dead = false

@onready var ray_cast_right = $RayCastRight
@onready var ray_cast_left = $RayCastLeft
@onready var animated_sprite = $AnimatedSprite2D
@onready var killzone = $Killzone
@onready var death_sound = $DeathSound

func _ready():
	add_to_group("enemy")
	killzone.add_to_group("enemy")

func _process(_delta: float) -> void:
	if is_dead:
		return
	
	if ray_cast_right.is_colliding():
		direction = -1
		animated_sprite.flip_h = true
	if ray_cast_left.is_colliding():
		direction = 1
		animated_sprite.flip_h = false
	
	position.x += direction * SPEED * _delta

func die():
	if is_dead:
		return
	
	is_dead = true
	direction = 0
	
	LevelManager.zombie_killed() 
	
	if killzone:
		killzone.set_deferred("monitoring", false)  # ← отключаем детекцию
		killzone.set_deferred("monitorable", false) # ← отключаем видимость для других
		
	
	if animated_sprite:
		death_sound.play()
		animated_sprite.play("death")
	
	#await get_tree().create_timer(5.0).timeout
	#queue_free()
