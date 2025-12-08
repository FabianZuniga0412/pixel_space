extends Control

@onready var time_label: Label = $VBoxContainer/TimeLabel
@onready var enemies_label: Label = $VBoxContainer/EnemiesLabel
@onready var score_label: Label = $VBoxContainer/ScoreLabel

var game_start_time: float = 0.0
var enemies_destroyed: int = 0
var score: int = 0

func _ready() -> void:
	game_start_time = Time.get_ticks_msec() / 1000.0
	
	# Iniciar el sistema de velocidad progresiva
	Global.start_game()
	
	# Connect to player signals if they exist
	var player = get_tree().get_first_node_in_group("player")
	if player:
		# Connect to player death signal to save score
		if player.has_signal("player_died"):
			player.player_died.connect(_on_player_died)
	
	# Connect to enemy destruction signals
	# We'll track this through the PlayerBullet script

func _process(delta: float) -> void:
	# Update time survived
	var current_time = Time.get_ticks_msec() / 1000.0
	var time_survived = current_time - game_start_time
	time_label.text = "Time: " + format_time(time_survived)
	
	# Update enemies destroyed
	enemies_label.text = "Enemies Destroyed: " + str(enemies_destroyed)
	
	# Update score
	score_label.text = "Score: " + str(score)
	
	# Calculate score: time bonus + enemy kills
	update_score()

func format_time(seconds: float) -> String:
	var minutes = int(seconds) / 60
	var secs = int(seconds) % 60
	var milliseconds = int((seconds - int(seconds)) * 100)
	return "%02d:%02d.%02d" % [minutes, secs, milliseconds]

func update_score() -> void:
	# Score calculation:
	# - 10 points per enemy destroyed
	# - 1 point per second survived
	var time_bonus = int((Time.get_ticks_msec() / 1000.0) - game_start_time)
	var kill_bonus = enemies_destroyed * 10
	score = kill_bonus + time_bonus

func add_enemy_kill() -> void:
	enemies_destroyed += 1

func _on_player_died() -> void:
	# Save score to Global for leaderboard
	Global.final_score = score
	Global.time_survived = (Time.get_ticks_msec() / 1000.0) - game_start_time
	Global.enemies_destroyed = enemies_destroyed
	print("Game Over! Final Score: ", score)

func get_game_stats() -> Dictionary:
	return {
		"score": score,
		"time": (Time.get_ticks_msec() / 1000.0) - game_start_time,
		"enemies": enemies_destroyed
	}

