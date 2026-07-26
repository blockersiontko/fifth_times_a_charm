extends CanvasLayer

@onready var gun = get_tree().current_scene.get_node("Player/Gun")

signal upgrade_chosen(type: String)

var available_upgrades = [
	"bullet_speed",
	"speed",
	"damage",
	"dash_speed",
	"acceleration",
	"friction",
	"dash_time",
	"dash_cooldown"
]

@onready var buttons = [$Control/HBoxContainer/OptionButton, $Control/HBoxContainer/OptionButton2]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	Input.mouse_mode = Input.MOUSE_MODE_CONFINED
	hide()

func show_upgrade_options() -> void:
	get_tree().paused = true
	show()
	
	var shuffled = available_upgrades.duplicate()
	shuffled.shuffle()
	var choices = shuffled.slice(0, buttons.size())
	
	for i in buttons.size():
		buttons[i].text = choices[i].capitalize()
		for connection in buttons[i].pressed.get_connections():
			buttons[i].pressed.disconnect(connection["callable"])
		buttons[i].pressed.connect(_on_upgrade_selected.bind(choices[i]))

func _on_upgrade_selected(type: String) -> void:
	upgrade_chosen.emit(type)
	
	gun.ignore_next_shot = true
	
	hide()
	
	get_tree().paused = false
