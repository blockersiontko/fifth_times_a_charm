extends Button

var muted := false
var master_bus := AudioServer.get_bus_index("Master")  # lub "Music", jeśli masz osobny bus

func _ready():
	pressed.connect(_on_pressed)
	process_mode = Node.PROCESS_MODE_ALWAYS

func _input(event):
	if event.is_action_pressed("mute"):
		toggle_mute()

func _on_pressed():
	toggle_mute()

func toggle_mute():
	muted = !muted
	AudioServer.set_bus_mute(master_bus, muted)
	text = "🔇" if muted else "🔊"
