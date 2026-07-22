extends CharacterBody2D

@export var speed : int = 1400
var direction: Vector2 = Vector2.ZERO
var despawn_time = 1

func _ready() -> void:
	rotation = direction.angle()
	despawn()
	
func _physics_process(delta: float) -> void:
	velocity = direction * speed
	move_and_slide()

func set_direction(dir: Vector2):
	direction = dir.normalized()

func despawn() -> void:
	await get_tree().create_timer(despawn_time).timeout
	queue_free()
