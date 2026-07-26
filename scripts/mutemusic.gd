extends Button

@onready var music_player: AudioStreamPlayer = get_tree().current_scene.get_node("AudioStreamPlayer")
var muted := false

func _ready():
	pressed.connect(_on_pressed)

func _input(event):
	if event.is_action_pressed("mute"):
		toggle_mute()

func _on_pressed():
	toggle_mute()

func toggle_mute():
	muted = !muted
	music_player.stream_paused = muted
	text = "🔇" if muted else "🔊"
