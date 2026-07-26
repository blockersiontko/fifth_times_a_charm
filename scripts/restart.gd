extends CanvasLayer

@onready var score_text = $Control/Score

func _ready():
	process_mode = Node.PROCESS_MODE_ALWAYS

func _process(delta):
	if visible and Input.is_action_just_pressed("restart"):
		get_tree().paused = false
		Score.reset_score()
		get_tree().reload_current_scene()

func show_score():
	score_text.text = "Score: " + str(Score.score)
