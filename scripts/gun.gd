extends Node2D

var ammo_state := 1
const MAX_STATE := 6

@onready var player: Player = $".."
@onready var camera = $"../Camera2D"
@onready var marker_2d: Marker2D = $Sprite2D/Marker2D
@onready var ui = get_tree().current_scene.get_node("CL_UI/UI")
@onready var ui_anim = get_tree().current_scene.get_node("CL_UI/UI/Ammo/AnimatedSprite2D")

const BULLET = preload("res://scenes/bullet_shot.tscn")

func _process(delta: float) -> void:
	look_at(get_global_mouse_position())
	
	rotation_degrees = wrap(rotation_degrees, 0, 360)
	if rotation_degrees > 90 and rotation_degrees < 270:
		scale.y = -0.5
	else:
		scale.y = 0.5
		
	if Input.is_action_just_pressed("shoot") and ammo_state < MAX_STATE:
		$shootSound.pitch_scale = randf_range(0.7, 1)
		$shootSound.play()
		shoot()
		
		$"../Camera2D".add_trauma(0.10)

func shoot() -> void:
	ammo_state += 1
	ui.update_ammo(ammo_state)
	
	if ammo_state > MAX_STATE:
		ammo_state = MAX_STATE
	
	ui_anim.play("State" + str(ammo_state))
	
	var bullet_shot = BULLET.instantiate()
	bullet_shot.global_position = marker_2d.global_position
	
	var dir = get_global_mouse_position() - marker_2d.global_position
	bullet_shot.set_direction(dir)
	
	bullet_shot.speed = player.bullet_speed
	
	get_tree().current_scene.add_child(bullet_shot)
