class_name Player
extends CharacterBody2D

signal died

var can_dash := true
var is_dashing := false
var is_dead := false

var animation_state := 0

enum AnimState { IDLE, DASH, DAMAGE_TAKEN, SHOT }

@onready var restart_menu = get_tree().current_scene.get_node("Restart")
@onready var dash_particles: GPUParticles2D = $DashParticles
@onready var sprite = $AnimatedSprite2D
@onready var damaged_sound: AudioStreamPlayer = $DamagedSound
@onready var dash_sound: AudioStreamPlayer = $DashSound
@onready var game_over: AudioStreamPlayer = $GameOver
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

var dash_sounds = [
	preload("res://audio/jump(1).wav"),
	preload("res://audio/jump(2).wav"),
	preload("res://audio/jump(3).wav"),
	preload("res://audio/jump(4).wav"),
	preload("res://audio/jump(5).wav")
]

var game_over_sounds = [
	preload("res://audio/159408__noirenex__life-lost-game-over.wav"),
	preload("res://audio/game_over.wav")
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

func set_animation_state(new_state: AnimState) -> void:
	if is_dead:
		return
	
	animation_state = new_state
	
	match new_state:
		AnimState.IDLE:
			sprite.play("Idle")
		AnimState.DASH:
			sprite.play("Dash")
		AnimState.DAMAGE_TAKEN:
			sprite.play("DamageTaken")
		AnimState.SHOT:
			sprite.play("Shot")

func _physics_process(delta):
	if is_dead:
		return
	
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
	if is_dead:
		return
	
	dash_sound.stream = dash_sounds.pick_random()
	dash_sound.pitch_scale = randf_range(0.5, 1.5)
	dash_sound.volume_db = randf_range(-3, 1)
	
	dash_sound.play()
	
	can_dash = false
	is_dashing = true
	
	var dash_direction = direction.normalized()
	
	dash_particles.global_position = global_position + Vector2(0, 16)
	dash_particles.rotation = dash_direction.angle() + PI
	dash_particles.restart()
	dash_particles.emitting = true
	
	set_animation_state(AnimState.DASH)
	
	velocity = dash_direction * dash_speed
	
	await get_tree().create_timer(dash_time).timeout
	
	set_animation_state(AnimState.IDLE)
	
	is_dashing = false
	
	await get_tree().create_timer(dash_cooldown).timeout
	can_dash = true

func upgrade(type: String):
	match type:
		"bullet_speed":
			bullet_speed += 150
		"speed":
			speed += 50
		"damage":
			damage += 1.1
		"dash_speed":
			dash_speed += 100
		"acceleration":
			acceleration += 100
		"friction":
			friction += 50
		"dash_time":
			dash_time += 0.1
		"dash_cooldown":
			dash_cooldown -= 0.1

func take_damage(amount: int):
	
	if is_dead:
		return
	
	set_animation_state(AnimState.DAMAGE_TAKEN)
	
	hp -= amount
	
	damaged_sound.stream = damaged_sounds.pick_random()
	damaged_sound.pitch_scale = randf_range(0.5, 1.5)
	damaged_sound.volume_db = randf_range(-3, 1)
	
	damaged_sound.play()
	await damaged_sound.finished
	set_animation_state(AnimState.IDLE)
	
	camera.add_trauma(0.5)
	
	if hp <= 0:
		die()

func _ready():
	hurtbox.body_entered.connect(_on_hurtbox_body_entered)
	start_bob()
	restart_menu.hide()

func _on_hurtbox_body_entered(body):
	if body.is_in_group("enemies"):
		take_damage(body.damage)

		var push_direction = body.global_position.direction_to(global_position)
		body.knockback(push_direction)

func die():
	if is_dead:
		return
	
	is_dead = true
	
	hide()

	set_process(false)
	set_physics_process(false)
	$HurtBox.set_deferred("monitoring", false)

	velocity = Vector2.ZERO
	
	for enemy in get_tree().get_nodes_in_group("enemies"):
		enemy.stop_chasing()
	
	died.emit()
	
	restart_menu.show_score()
	restart_menu.show()
	
	game_over.stream = game_over_sounds[0]
	game_over.play()
	await game_over.finished
	game_over.stream = game_over_sounds[1]
	game_over.play()

func start_bob():
	if is_dead:
		return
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
	if is_dead:
		return
	if bob_tween:
		bob_tween.kill()
	var reset_tween = create_tween()
	reset_tween.set_trans(Tween.TRANS_SINE)
	reset_tween.set_ease(Tween.EASE_OUT)
	reset_tween.tween_property(sprite, "position:y", 0.0, 0.15)

func start_walk_sway():
	if is_dead:
		return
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
	if is_dead:
		return
	if bob_tween:
		bob_tween.kill()
	var reset_tween = create_tween()
	reset_tween.set_trans(Tween.TRANS_SINE)
	reset_tween.set_ease(Tween.EASE_OUT)
	reset_tween.tween_property(sprite, "position:x", 0.0, 0.15)
