extends Control

@onready var leaderboard_list: VBoxContainer = $VBoxContainer/ScrollContainer/LeaderboardList
@onready var back_button: Button = $VBoxContainer/BackButton

func _ready() -> void:
	back_button.pressed.connect(_on_back_pressed)
	load_leaderboard()

func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func load_leaderboard() -> void:
	if not BackendConfig.is_configured():
		show_offline_fallback(BackendConfig.get_missing_configuration_message())
		return

	print("Loading leaderboard from: ", BackendConfig.get_leaderboard_url())

	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_leaderboard_loaded)

	var error = http.request(
		BackendConfig.get_leaderboard_url(),
		BackendConfig.get_rest_headers(),
		HTTPClient.METHOD_GET
	)

	if error != OK:
		show_offline_fallback("Failed to load leaderboard (error: " + str(error) + ")")
		print("Request error: ", error)

func _on_leaderboard_loaded(result, response_code, headers, body) -> void:
	print("Leaderboard request completed:")
	print("  Result: ", result)
	print("  Response code: ", response_code)

	if result != 0:
		var error_msg = "Connection failed: "
		match result:
			2:
				error_msg += "Can't connect to server"
			3:
				error_msg += "Can't resolve host"
			5:
				error_msg += "SSL/HTTPS error"
			6:
				error_msg += "No response from server"
			_:
				error_msg += "Error " + str(result)
		show_offline_fallback(error_msg)
		print("Error details: ", error_msg)
		return

	if response_code != 200:
		var body_text = ""
		if body != null and body.size() > 0:
			body_text = body.get_string_from_utf8()
		show_offline_fallback("Server error: " + str(response_code))
		print("Response body: ", body_text)
		return

	var body_text = body.get_string_from_utf8()
	print("Response body: ", body_text)
	var data = JSON.parse_string(body_text)

	if data == null:
		show_offline_fallback("Invalid server response")
		print("Failed to parse JSON. Body was: ", body_text)
		return

	clear_leaderboard_list()

	if data is Array:
		var entries = data
		if entries.size() == 0:
			show_empty_state()
			return

		for i in range(entries.size()):
			var entry = entries[i]
			var label = Label.new()
			var rank = i + 1
			var name = entry.get("nickname", "Unknown")
			var score = entry.get("score", 0)
			label.text = "%d. %s - Score: %d" % [rank, name, score]
			leaderboard_list.add_child(label)
	else:
		show_offline_fallback("No leaderboard data available")

func clear_leaderboard_list() -> void:
	for child in leaderboard_list.get_children():
		child.queue_free()

func show_error(message: String) -> void:
	var error_label = Label.new()
	error_label.text = message
	error_label.add_theme_color_override("font_color", Color.RED)
	leaderboard_list.add_child(error_label)

func show_offline_fallback(message: String) -> void:
	clear_leaderboard_list()
	show_error("Online leaderboard unavailable.")

	var detail_label = Label.new()
	detail_label.text = message
	detail_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	detail_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	leaderboard_list.add_child(detail_label)

	if Global.final_score > 0:
		var local_run_label = Label.new()
		var local_name = Global.player_name if not Global.player_name.is_empty() else "YOU"
		local_run_label.text = "Latest local run: %s - Score: %d" % [local_name, Global.final_score]
		local_run_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		leaderboard_list.add_child(local_run_label)

	var retry_label = Label.new()
	retry_label.text = "You can still play normally and try the leaderboard again later."
	retry_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	retry_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	leaderboard_list.add_child(retry_label)

func show_empty_state() -> void:
	clear_leaderboard_list()

	if Global.last_submit_succeeded and Global.final_score > 0:
		var pending_label = Label.new()
		pending_label.text = "Your score was saved. The leaderboard may take a moment to refresh."
		pending_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		pending_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		leaderboard_list.add_child(pending_label)

	var empty_label = Label.new()
	empty_label.text = "No scores yet. Be the first!"
	empty_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	leaderboard_list.add_child(empty_label)
