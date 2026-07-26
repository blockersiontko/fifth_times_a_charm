extends Label

@onready var score_text = $Score

func show_score():
	print("Restart widzi:", Score.score)
	score_text.text = "Score: " + str(Score.score)
