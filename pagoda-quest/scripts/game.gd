extends Node2D

var score = 0

@onready var score_label = $gamemanager/HUD/ScoreLabel
@onready var health_label = $gamemanager/HUD/HealthLabel


func add_point():
	score += 1
	score_label.text = "You collected " + str(score) + " coins."


# Runs every time the player sends the health_changed signal.
func _on_player_health_changed(new_health):
	health_label.text = "Health: " + str(new_health)
