extends Area2D

@onready var animated_sprite = $AnimatedSprite2D
@onready var open_sound = $OpenSound
@onready var close_sound = $CloseSound
@onready var static_body = $StaticBody2D
@onready var door_collision = $StaticBody2D/CollisionShape2D
@onready var bullet_holes = [
	$BulletHole1,
	$BulletHole2,
	$BulletHole3,
	$BulletHole4
]

var is_open = false
var available_holes = [0, 1, 2, 3]
var used_holes = []
var saved_holes_state = []
var is_animating = false

func _ready():
	add_to_group("door")
	hide_all_holes()

func hide_all_holes():
	for hole in bullet_holes:
		hole.visible = false

func restore_holes():
	for hole_index in saved_holes_state:
		bullet_holes[hole_index].visible = true

func show_bullet_hole():
	if is_open or available_holes.size() == 0:
		return false
	
	var random_index = randi() % available_holes.size()
	var hole_index = available_holes[random_index]
	
	available_holes.remove_at(random_index)
	used_holes.append(hole_index)
	
	bullet_holes[hole_index].visible = true
	return true

func open_door():
	if is_open or is_animating:
		return
	
	is_animating = true
	is_open = true
	saved_holes_state = used_holes.duplicate()
	hide_all_holes()
	
	animated_sprite.play("open")
	open_sound.play()
	await animated_sprite.animation_finished
	
	door_collision.set_deferred("disabled", true)
	is_animating = false

func close_door():
	if not is_open or is_animating:
		return
	
	is_animating = true
	is_open = false
	close_sound.play()
	animated_sprite.play("close")
	await animated_sprite.animation_finished
	
	door_collision.set_deferred("disabled", false)
	restore_holes()
	is_animating = false

func _input(event):
	if event is InputEventMouseButton and event.pressed and not is_animating:
		if event.button_index == MOUSE_BUTTON_LEFT:
			var mouse_pos = get_global_mouse_position()
			if has_point(mouse_pos):
				if is_open:
					close_door()
				else:
					open_door()

func has_point(point: Vector2) -> bool:
	var local_point = to_local(point)
	var shape = $CollisionShape2D.shape
	if shape is RectangleShape2D:
		var rect = Rect2(-shape.extents, shape.extents * 2)
		return rect.has_point(local_point)
	return false
