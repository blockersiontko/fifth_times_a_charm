extends CharacterBody2D

@onready var death_particles: GPUParticles2D = $DeathParticles
@onready var hit_sound: AudioStreamPlayer2D = $HitSound

var hit_sounds = [
	preload("res://audio/hitHurt.wav"),
	preload("res://audio/hitHurt(1).wav"),
	preload("res://audio/hitHurt(2).wav"),
	preload("res://audio/hitHurt(3).wav")
]

var health = 1
func take_damage(amount):
	
	hit_sound.stream = hit_sounds.pick_random()
	hit_sound.pitch_scale = randf_range(0.5, 1.5)
	hit_sound.volume_db = randf_range(-3, 1)

	await get_tree().create_timer(0.01).timeout
	die()

func die():
	death_particles.emitting = true
	hit_sound.play()
	
	remove_child(death_particles)
	get_parent().add_child(death_particles)
	
	death_particles.global_position = global_position
	
	await hit_sound.finished
	queue_free()
