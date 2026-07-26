extends Label

@onready var score_text = $Score

func show_score():
	score_text.text = "Score: " + str(Score.score)
