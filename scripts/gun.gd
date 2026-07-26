extends Node2D

var ignore_next_shot := false
var was_paused := false

var reload_id := 0
var ammo_state := 1
const MAX_STATE := 6

@onready var ammo_label: Label = get_tree().current_scene.get_node("CL_UI/AmmoLabel")
@onready var player: Player = $".."
@onready var camera = $"../Camera2D"
@onready var marker_2d: Marker2D = $Sprite2D/Marker2D
@onready var cantshoot: AudioStreamPlayer = get_tree().current_scene.get_node("CL_UI/CantShoot")
@onready var countdown: AudioStreamPlayer = get_tree().current_scene.get_node("CL_UI/Countdown")
@onready var ui = get_tree().current_scene.get_node("CL_UI/UI")
@onready var ui_anim = get_tree().current_scene.get_node("CL_UI/UI/Ammo/AnimatedSprite2D")

var ammo := 5
var ammo_label_tween: Tween

var is_reloading := false
@export var reload_time := 3.0

var countdown_sounds = [
	preload("res://audio/pixelated_one.wav"),
	preload("res://audio/pixelated_two.wav"),
	preload("res://audio/pixelated_three.wav"),
	preload("res://audio/pixelated_four.wav"),
	preload("res://audio/pixelated_five.wav"),
	preload("res://audio/blipSelect.wav")
]

const BULLET = preload("res://scenes/bullet_shot.tscn")

func _process(delta: float) -> void:
	
	if ignore_next_shot:
		if !Input.is_action_pressed("shoot"):
				ignore_next_shot = false
		return
		
	if get_tree().paused:
		was_paused = true
		return
	
	if was_paused:
		if Input.is_action_pressed("shoot"):
			return
		else:
			was_paused = false
			
	if player.is_dead:
		return
		
	look_at(get_global_mouse_position())
	
	rotation_degrees = wrap(rotation_degrees, 0, 360)
	if rotation_degrees > 90 and rotation_degrees < 270:
		scale.y = -0.5
	else:
		scale.y = 0.5
		
	if is_reloading:
		return
		
	if Input.is_action_just_pressed("shoot") and ammo_state < MAX_STATE:
		$shootSound.pitch_scale = randf_range(0.7, 1)
		$shootSound.play()
		shoot()
		
		$"../Camera2D".add_trauma(0.10)
	
	if Input.is_action_just_pressed("shoot") and ammo_state >= MAX_STATE:
		cantshoot.stop()
		cantshoot.play()
	
func shoot() -> void:
	
	if get_tree().paused or player.is_dead:
		return
	
	ammo_state += 1
	ammo -= 1
	ui.update_ammo(ammo_state)
	
	if ammo_state > MAX_STATE:
		ammo_state = MAX_STATE
	
	ui_anim.play("State" + str(ammo_state))
	
	show_ammo_label()
	
	var bullet_shot = BULLET.instantiate()
	bullet_shot.global_position = marker_2d.global_position
	bullet_shot.damage = player.damage
	
	var dir = get_global_mouse_position() - marker_2d.global_position
	bullet_shot.set_direction(dir)
	
	bullet_shot.speed = player.bullet_speed
	
	get_tree().current_scene.add_child(bullet_shot)
	
	if ammo <= 0:
		if not player.is_dead:
			start_reload()

func start_reload() -> void:
	is_reloading = true
	reload_id += 1
	var current_id = reload_id
	ammo_label.text = "Reloading..."
	
	await get_tree().create_timer(reload_time, false).timeout
	
	if current_id != reload_id:
		return
	
	is_reloading = false
	reset_ammo()

func show_ammo_label() -> void:
	
	if ammo_label_tween:
		ammo_label_tween.kill()
	
	if ammo >= 1 and ammo <= 5:
		countdown.stop()
		countdown.stream = countdown_sounds[ammo - 1]
		countdown.play()
	
	ammo_label.text = str(ammo)
	ammo_label.modulate.a = 1.0
	ammo_label.scale = Vector2(1.4, 1.4)
	
	ammo_label_tween = create_tween()
	ammo_label_tween.set_parallel(true)
	
	ammo_label_tween.tween_property(ammo_label, "scale", Vector2.ONE, 0.5)\
		.set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	
	ammo_label_tween.chain().tween_interval(0.2)
	ammo_label_tween.chain().tween_property(ammo_label, "modulate:a", 0.0, 0.6)

func reset_ammo() -> void:
	reload_id += 1
	is_reloading = false
	ammo = 5
	ammo_state = 1
	ui_anim.play("State1")
	show_ammo_label()
