extends Node

var score = 0

@onready var score_label = $HUD/HealthLabel
@onready var health_label = $HUD/ScoreLabel

func _ready():
	# Add this node to a group so enemies can find it easily
	add_to_group("game_manager")
	health_label.text = "Health: 3"
	# Optional: Initialize score text on start
	score_label.text = "Score: " + str(score)

# Added 'amount = 1' so coins still add 1, while enemies can pass 100
func add_point(amount: int = 1):
	score += amount
	# Updated text so it makes sense for both coins and enemies
	score_label.text = "Score: " + str(score)

func _on_player_health_changed(new_health):
	if not is_node_ready():
		await ready
	health_label.text = "Health: " + str(new_health)
