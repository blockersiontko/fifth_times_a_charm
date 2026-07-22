extends Node

func _ready() -> void:
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	Input.set_custom_mouse_cursor(
	preload("res://sprite/crosshair.png"),
	Input.CURSOR_ARROW,
	Vector2(16, 17)
)

func _process(delta) -> void:
	if Input.is_action_just_pressed("menu"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
