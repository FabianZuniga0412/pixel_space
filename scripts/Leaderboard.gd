extends Control

@onready var leaderboard_list: VBoxContainer = $VBoxContainer/ScrollContainer/LeaderboardList
@onready var back_button: Button = $VBoxContainer/BackButton

var api_url = "http://localhost:3000"

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	load_leaderboard()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func load_leaderboard() -> void:
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_leaderboard_loaded)
	
	var error = http.request(
		api_url + "/leaderboard",
		[],
		HTTPClient.METHOD_GET
	)
	
	if error != OK:
		show_error("Failed to load leaderboard")

func _on_leaderboard_loaded(result, response_code, headers, body) -> void:
	if response_code != 200:
		show_error("Server error: " + str(response_code))
		return
	
	var data = JSON.parse_string(body.get_string_from_utf8())
	
	if data == null:
		show_error("Invalid server response")
		return
	
	# Clear existing entries
	for child in leaderboard_list.get_children():
		child.queue_free()
	
	# Display leaderboard entries
	if data.has("leaderboard") and data["leaderboard"] is Array:
		var entries = data["leaderboard"]
		for i in range(entries.size()):
			var entry = entries[i]
			var label = Label.new()
			var rank = i + 1
			var name = entry.get("name", "Unknown")
			var score = entry.get("score", 0)
			var time = entry.get("time", 0.0)
			var enemies = entry.get("enemies", 0)
			
			label.text = "%d. %s - Score: %d (Time: %.1fs, Kills: %d)" % [rank, name, score, time, enemies]
			leaderboard_list.add_child(label)
	else:
		show_error("No leaderboard data available")

func show_error(message: String) -> void:
	var error_label = Label.new()
	error_label.text = message
	error_label.add_theme_color_override("font_color", Color.RED)
	leaderboard_list.add_child(error_label)

