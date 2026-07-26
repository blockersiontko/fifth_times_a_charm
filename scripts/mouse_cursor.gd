extends Node

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	
	var html_color = "#f5cac3"
	var color = Color.html(html_color)
	
	var cursor = preload("res://sprite/crosshairnew.png")
	var image = cursor.get_image()
	
	for x in range(image.get_width()):
		for y in range(image.get_height()):
			var pixel = image.get_pixel(x, y)
			
			if pixel.r > 0.8 and pixel.g > 0.8 and pixel.b > 0.8:
				image.set_pixel(
					x,
					y,
					Color(color.r, color.g, color.b, pixel.a)
				)
	
	Input.set_custom_mouse_cursor(
		ImageTexture.create_from_image(image),
		Input.CURSOR_ARROW,
		Vector2(16, 17)
	)

func _process(delta) -> void:
	if Input.is_action_just_pressed("menu"):
		if Input.mouse_mode == Input.MOUSE_MODE_CONFINED:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CONFINED
