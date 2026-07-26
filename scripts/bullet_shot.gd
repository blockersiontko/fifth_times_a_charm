extends CharacterBody2D

var damage := 1.0

@export var speed := 1700
@onready var camera = get_tree().current_scene.get_node("Player/Camera2D")
@onready var score_label: Label = get_tree().current_scene.get_node("CL_UI/ScoreCount")

var direction: Vector2 = Vector2.ZERO
var despawn_time = 1
var already_hit: Array = []

func _ready() -> void:
	rotation = direction.angle()
	despawn()
	
func _physics_process(delta: float) -> void:
	var motion = direction * speed * delta
	var collision = move_and_collide(motion, true)

	if collision:
		var collider = collision.get_collider()
		
		if collider.is_in_group("enemies") and not already_hit.has(collider):
			already_hit.append(collider)
			
			collider.take_damage(damage)
			camera.add_trauma(0.25)
			
			Score.add_point(50)
			score_label.text = "Score: " + str(Score.score)
	
	position += motion

func set_direction(dir: Vector2):
	direction = dir.normalized()

func despawn() -> void:
	await get_tree().create_timer(despawn_time).timeout
	queue_free()
