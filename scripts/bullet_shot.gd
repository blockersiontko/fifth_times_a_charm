extends CharacterBody2D

@onready var camera = get_tree().current_scene.get_node("Player/Camera2D")

@export var speed : int = 1700
var direction: Vector2 = Vector2.ZERO
var despawn_time = 1

func _ready() -> void:
	rotation = direction.angle()
	despawn()
	
func _physics_process(delta: float) -> void:
	var collision = move_and_collide(direction * speed * delta)

	if collision:
		var collider = collision.get_collider()

		if collider.is_in_group("enemies"):
			collider.take_damage(1)
			queue_free()
			camera.add_trauma(0.25)

func set_direction(dir: Vector2):
	direction = dir.normalized()

func despawn() -> void:
	await get_tree().create_timer(despawn_time).timeout
	queue_free()
