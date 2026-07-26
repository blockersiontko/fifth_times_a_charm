extends CanvasLayer

@onready var restart = get_tree().current_scene.get_node("Restart")

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func _process(delta):
	if Input.is_action_just_pressed("menu"):
		if restart.visible:
			go_to_main_menu()
		else:
			toggle_pause()

func toggle_pause():
	if get_tree().paused:
		get_tree().paused = false
		hide()
		Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	else:
		get_tree().paused = true
		show()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func go_to_main_menu():
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
