extends Node2D

@onready var marker_2d: Marker2D = $Sprite2D/Marker2D
const BULLET = preload("res://scenes/bullet_shot.tscn")

func _process(delta: float) -> void:
	look_at(get_global_mouse_position())
	
	rotation_degrees = wrap(rotation_degrees, 0, 360)
	if rotation_degrees > 90 and rotation_degrees < 270:
		scale.y = -0.5
	else:
		scale.y = 0.5
		
	if Input.is_action_just_pressed("shoot"):
		$shootSound.pitch_scale = randf_range(0.7, 1)
		$shootSound.play()
		shoot()
		
		await $shootSound.finished
		$shootSound.pitch_scale = 1.0

func shoot() -> void:
	var bullet_shot = BULLET.instantiate()
	bullet_shot.global_position = marker_2d.global_position
	
	var dir = get_global_mouse_position() - marker_2d.global_position
	bullet_shot.set_direction(dir)
	
	get_tree().current_scene.add_child(bullet_shot)
