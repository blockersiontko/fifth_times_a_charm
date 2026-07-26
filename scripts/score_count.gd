extends Label

@onready var score_label = get_tree().current_scene.get_node("CL_UI/ScoreCount")

signal score_changed(new_score)
signal all_enemies_defeated

var score := 0

func add_point(amount := 50):
	score += amount
	print("Score autoload:", score)
	score_changed.emit(score)
