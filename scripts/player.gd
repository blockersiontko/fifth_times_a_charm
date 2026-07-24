class_name Player
extends CharacterBody2D

var can_dash = true
var is_dashing = false

@onready var damaged_sound: AudioStreamPlayer = $DamagedSound
@onready var camera = get_tree().current_scene.get_node("Player/Camera2D")

var damaged_sounds = [
	preload("res://audio/hitHurt(4).wav"),
	preload("res://audio/hitHurt(5).wav"),
	preload("res://audio/hitHurt(6).wav"),
	preload("res://audio/hitHurt(7).wav"),
	preload("res://audio/hitHurt(8).wav"),
	preload("res://audio/hitHurt(9).wav"),
	preload("res://audio/hitHurt(10).wav")
]

@onready var hurtbox = $HurtBox

@export var hp := 3

@export var bullet_speed : int = 1700
@export var speed := 600.0
@export var damage := 1.0
@export var dash_speed := 1200.0
@export var acceleration := 2000.0
@export var friction := 2500.0
@export var dash_time := 0.15
@export var dash_cooldown := 3

func _physics_process(delta):
	var input = Vector2(
		Input.get_axis("left", "right"),
		Input.get_axis("up", "down")
	)
	
	if Input.is_action_just_pressed("dash") and can_dash and input != Vector2.ZERO:
		dash(input)

	if input != Vector2.ZERO:
		velocity = velocity.move_toward(input.normalized() * speed, acceleration * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)

	move_and_slide()

func dash(direction):
	can_dash = false
	is_dashing = true
	
	velocity = direction.normalized() * dash_speed
	
	await get_tree().create_timer(dash_time).timeout
	
	is_dashing = false
	
	await get_tree().create_timer(dash_cooldown).timeout
	can_dash = true

func upgrade(type: String):
	match type:
		"bullet_speed":
			bullet_speed += 100
		"speed":
			speed += 50
		"damage":
			damage *= 1.1
		"dash_speed":
			dash_speed += 100
		"acceleration":
			acceleration += 100
		"friction":
			friction += 50
		"dash_time":
			dash_time += 0.05
		"dash_cooldown":
			dash_cooldown -= 0.1

func take_damage(amount: int):
	hp -= amount
	
	damaged_sound.stream = damaged_sounds.pick_random()
	damaged_sound.pitch_scale = randf_range(0.5, 1.5)
	damaged_sound.volume_db = randf_range(-3, 1)
	
	damaged_sound.play()
	
	camera.add_trauma(0.5)
	
	if hp <= 0:
		die()

func _ready():
	hurtbox.body_entered.connect(_on_hurtbox_body_entered)

func _on_hurtbox_body_entered(body):
	if body.is_in_group("enemies"):
		take_damage(body.damage)

		var push_direction = body.global_position.direction_to(global_position)
		body.knockback(push_direction)

func die():
	hide()

	set_process(false)
	set_physics_process(false)
	$HurtBox.set_deferred("monitoring", false)

	velocity = Vector2.ZERO
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.stop_chasing()
