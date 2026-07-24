extends CharacterBody2D

var can_dash = true
var is_dashing = false

@export var speed := 600.0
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
