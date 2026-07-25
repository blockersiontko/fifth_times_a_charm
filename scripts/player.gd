class_name Player
extends CharacterBody2D

var can_dash = true
var is_dashing = false

@onready var dash_particles: GPUParticles2D = $DashParticles
@onready var sprite = $AnimatedSprite2D
@onready var damaged_sound: AudioStreamPlayer = $DamagedSound
@onready var camera = get_tree().current_scene.get_node("Player/Camera2D")

var bob_tween: Tween
var was_idle := false

@export var bob_amount := 7.0
@export var bob_duration := 0.6
@export var sway_amount := 3.0
@export var sway_duration := 0.25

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
	
	var is_idle = velocity.length() < 10.0 and not is_dashing
	
	if is_idle != was_idle:
		was_idle = is_idle
		if is_idle:
			stop_walk_sway()
			start_bob()
		else:
			stop_bob()
			start_walk_sway()

func dash(direction):
	can_dash = false
	is_dashing = true
	
	var dash_direction = direction.normalized()
	
	dash_particles.global_position = global_position + Vector2(0, 16)
	dash_particles.rotation = dash_direction.angle() + PI
	dash_particles.restart()
	dash_particles.emitting = true
	
	velocity = dash_direction * dash_speed
	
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
	start_bob()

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

func start_bob():
	if bob_tween:
		bob_tween.kill()
	sprite.position.y = 0
	bob_tween = create_tween()
	bob_tween.set_loops()
	bob_tween.set_trans(Tween.TRANS_SINE)
	bob_tween.set_ease(Tween.EASE_IN_OUT)
	bob_tween.tween_property(sprite, "position:y", -(bob_amount*0.5), bob_duration)
	bob_tween.tween_property(sprite, "position:y", 0.0, bob_duration)

func stop_bob():
	if bob_tween:
		bob_tween.kill()
	var reset_tween = create_tween()
	reset_tween.set_trans(Tween.TRANS_SINE)
	reset_tween.set_ease(Tween.EASE_OUT)
	reset_tween.tween_property(sprite, "position:y", 0.0, 0.15)

func start_walk_sway():
	if bob_tween:
		bob_tween.kill()
	sprite.position.x = 0
	bob_tween = create_tween()
	bob_tween.set_loops()
	bob_tween.set_trans(Tween.TRANS_SINE)
	bob_tween.set_ease(Tween.EASE_IN_OUT)
	bob_tween.tween_property(sprite, "position:x", -sway_amount, sway_duration)
	bob_tween.tween_property(sprite, "position:x", sway_amount, sway_duration * 2)
	bob_tween.tween_property(sprite, "position:x", 0.0, sway_duration)

func stop_walk_sway():
	if bob_tween:
		bob_tween.kill()
	var reset_tween = create_tween()
	reset_tween.set_trans(Tween.TRANS_SINE)
	reset_tween.set_ease(Tween.EASE_OUT)
	reset_tween.tween_property(sprite, "position:x", 0.0, 0.15)
