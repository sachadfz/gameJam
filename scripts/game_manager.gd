extends Node

var score = 0
@onready var score_label: Label = $ScoreLabel

func add_point(value: int):
	score += value
	score_label.text = "You have " + str(score) + " score"
	print(score)
