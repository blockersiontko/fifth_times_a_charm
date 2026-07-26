extends Label
signal score_changed(new_score)
signal all_enemies_defeated
var score := 0

func reset_score():
	score = 0
	score_changed.emit(score)

func add_point(amount := 50):
	score += amount
	score_changed.emit(score)
