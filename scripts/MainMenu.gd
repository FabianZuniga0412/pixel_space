extends Control

func _ready() -> void:
	# Connect button signals
	$VBoxContainer/StartButton.pressed.connect(_on_start_pressed)
	$VBoxContainer/HowToPlayButton.pressed.connect(_on_how_to_play_pressed)
	$VBoxContainer/LeaderboardButton.pressed.connect(_on_leaderboard_pressed)
	$VBoxContainer/ExitButton.pressed.connect(_on_exit_pressed)

func _on_start_pressed() -> void:
	# Go to game scene
	get_tree().change_scene_to_file("res://scenes/main.tscn")

func _on_how_to_play_pressed() -> void:
	# Go to how to play scene
	get_tree().change_scene_to_file("res://scenes/how_to_play.tscn")

func _on_leaderboard_pressed() -> void:
	# Go to leaderboard scene
	get_tree().change_scene_to_file("res://scenes/leaderboard.tscn")

func _on_exit_pressed() -> void:
	# Exit game
	get_tree().quit()

