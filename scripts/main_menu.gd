extends Node2D

@onready var audio_player: AudioStreamPlayer = $AudioStreamPlayer

func _ready() -> void:
	audio_player.finished.connect(_on_audio_finished)
	audio_player.play()

func _process(delta: float) -> void:
	pass

func _on_audio_finished():
	audio_player.play()
