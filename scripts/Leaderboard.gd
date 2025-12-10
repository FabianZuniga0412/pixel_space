extends Control

@onready var leaderboard_list: VBoxContainer = $VBoxContainer/ScrollContainer/LeaderboardList
@onready var back_button: Button = $VBoxContainer/BackButton

var api_url = "https://pixelspace-api-e6a0eucqcnbugme5.mexicocentral-01.azurewebsites.net"

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	load_leaderboard()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func load_leaderboard() -> void:
	print("Loading leaderboard from: ", api_url + "/scores/top")
	
	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_leaderboard_loaded)
	
	var error = http.request(
		api_url + "/scores/top",
		[],
		HTTPClient.METHOD_GET
	)
	
	if error != OK:
		show_error("Failed to load leaderboard (error: " + str(error) + ")")
		print("Request error: ", error)

func _on_leaderboard_loaded(result, response_code, headers, body) -> void:
	print("Leaderboard request completed:")
	print("  Result: ", result)
	print("  Response code: ", response_code)
	
	# Verificar resultado de la conexión (Godot 4)
	# HTTPRequest.RESULT_SUCCESS = 0
	if result != 0:
		var error_msg = "Connection failed: "
		match result:
			2:  # RESULT_CANT_CONNECT
				error_msg += "Can't connect to server"
			3:  # RESULT_CANT_RESOLVE
				error_msg += "Can't resolve host (check URL)"
			5:  # RESULT_TLS_HANDSHAKE_ERROR (antes SSL en Godot 3)
				error_msg += "SSL/HTTPS error"
			6:  # RESULT_NO_RESPONSE
				error_msg += "No response from server"
			_:
				error_msg += "Error " + str(result)
		show_error(error_msg)
		print("Error details: ", error_msg)
		return
	
	if response_code != 200:
		var body_text = ""
		if body != null and body.size() > 0:
			body_text = body.get_string_from_utf8()
		show_error("Server error: " + str(response_code))
		print("Response body: ", body_text)
		return
	
	var body_text = body.get_string_from_utf8()
	print("Response body: ", body_text)
	
	var data = JSON.parse_string(body_text)
	
	if data == null:
		show_error("Invalid server response")
		print("Failed to parse JSON. Body was: ", body_text)
		return
	
	# Clear existing entries
	for child in leaderboard_list.get_children():
		child.queue_free()
	
	# Backend returns array directly: [{ "score": ..., "name": ... }, ...]
	# Check if data is an array
	if data is Array:
		var entries = data
		if entries.size() == 0:
			show_error("No scores yet. Be the first!")
			return
		
		for i in range(entries.size()):
			var entry = entries[i]
			var label = Label.new()
			var rank = i + 1
			var name = entry.get("name", "Unknown")
			var score = entry.get("score", 0)
			
			# Backend only returns score and name, not time or enemies
			label.text = "%d. %s - Score: %d" % [rank, name, score]
			leaderboard_list.add_child(label)
	else:
		show_error("No leaderboard data available")

func show_error(message: String) -> void:
	var error_label = Label.new()
	error_label.text = message
	error_label.add_theme_color_override("font_color", Color.RED)
	leaderboard_list.add_child(error_label)
