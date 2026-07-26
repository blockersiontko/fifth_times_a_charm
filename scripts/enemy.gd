extends CharacterBody2D

signal enemy_died

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var death_particles: GPUParticles2D = $DeathParticles
@onready var hit_sound: AudioStreamPlayer2D = $HitSound
@export var run_speed: float = 245.0
@export var knockback_force := 1400.0

var can_chase := true

var knockback_velocity := Vector2.ZERO

var player: CharacterBody2D

var hit_sounds = [
	preload("res://audio/hitHurt.wav"),
	preload("res://audio/hitHurt(1).wav"),
	preload("res://audio/hitHurt(2).wav"),
	preload("res://audio/hitHurt(3).wav")
]

var health = 0.6
var damage = 1

func set_wave_health(wave: int) -> void:
	health = 0.6 + (wave - 1) * 0.1

func knockback(direction: Vector2):
	knockback_velocity = direction.normalized() * knockback_force

func _ready():
	add_to_group("enemies")
	player = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
	var movement_velocity = Vector2.ZERO

	if can_chase and is_instance_valid(player):
		var move_direction = global_position.direction_to(player.global_position)
		movement_velocity = move_direction * run_speed

	velocity = movement_velocity + knockback_velocity

	knockback_velocity = knockback_velocity.move_toward(
		Vector2.ZERO,
		2000 * delta
	)
	
	if velocity.x != 0:
		sprite.flip_h = velocity.x > 0

	move_and_slide()

func take_damage(amount):
	health -= amount
	
	if health <= 0:
		hit_sound.stream = hit_sounds.pick_random()
		hit_sound.pitch_scale = randf_range(0.5, 1.5)
		hit_sound.volume_db = randf_range(-3, 1)
		await get_tree().create_timer(0.01).timeout
		die()

func die():
	
	enemy_died.emit()
	
	death_particles.emitting = true
	hit_sound.play()
	
	remove_child(death_particles)
	get_parent().add_child(death_particles)
	
	death_particles.global_position = global_position
	
	remove_from_group("enemies")
	
	await hit_sound.finished
	queue_free()
	
	if get_tree().get_nodes_in_group("enemies").is_empty():
		Score.all_enemies_defeated.emit()

func _on_hurtbox_body_entered(body):
	if body is Player:
		body.take_damage(damage)

func stop_chasing():
	can_chase = false
	velocity = Vector2.ZERO
