extends Control

@onready var name_input = $NameInput
@onready var status_label = $StatusLabel
@onready var game_over_label: Label = $GameOverLabel

func _ready():
	if not $LoginButton.pressed.is_connected(_on_login_pressed) and not $LoginButton.pressed.is_connected(_on_login_button_pressed):
		$LoginButton.pressed.connect(_on_login_pressed)

	if has_node("SkipButton"):
		var skip_button = $SkipButton
		if not skip_button.pressed.is_connected(_on_skip_pressed):
			skip_button.pressed.connect(_on_skip_pressed)

	name_input.text_changed.connect(_on_name_changed)

	if Global.final_score > 0:
		var stats_text = "Score: %d\nTime: %.1fs\nEnemies: %d" % [
			Global.final_score,
			Global.time_survived,
			Global.enemies_destroyed
		]
		game_over_label.text = "GAME OVER\n\n" + stats_text
		name_input.visible = true
		name_input.editable = true
		name_input.text = ""
	else:
		game_over_label.visible = false

func _on_name_changed(new_text: String) -> void:
	var upper_text = new_text.to_upper()
	if new_text != upper_text:
		var cursor_pos = name_input.caret_column
		name_input.text = upper_text
		name_input.caret_column = cursor_pos

func _on_login_button_pressed() -> void:
	_on_login_pressed()

func _on_login_pressed():
	var player_name = name_input.text.strip_edges()

	if not _is_valid_nickname(player_name):
		status_label.text = "Name must be 3-5 letters"
		return

	if not BackendConfig.is_configured():
		status_label.text = BackendConfig.get_missing_configuration_message()
		return

	status_label.text = "Submitting score..."

	var body = {
		"nickname": player_name,
		"score": Global.final_score
	}
	var json_data = JSON.stringify(body)
	var headers = BackendConfig.get_json_headers()

	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_submit_score_completed)

	var error = http.request(
		BackendConfig.get_submit_score_url(),
		headers,
		HTTPClient.METHOD_POST,
		json_data
	)

	if error != OK:
		status_label.text = "Failed to send request"
		return

func _on_submit_score_completed(result, response_code, headers, body):
	print("Supabase submit completed:")
	print("  Result: ", result)
	print("  Response code: ", response_code)
	print("  Headers: ", headers)

	if result != 0:
		var error_msg = "Connection failed: "
		match result:
			1:
				error_msg += "Body size mismatch"
			2:
				error_msg += "Can't connect to server"
			3:
				error_msg += "Can't resolve host"
			4:
				error_msg += "Connection error"
			5:
				error_msg += "SSL/HTTPS error"
			6:
				error_msg += "No response from server"
			7:
				error_msg += "Response too large"
			8:
				error_msg += "Request failed"
			11:
				error_msg += "Too many redirects"
			_:
				error_msg += "Unknown error (" + str(result) + ")"
		status_label.text = error_msg
		print("Error details: ", error_msg)
		return

	var body_text = body.get_string_from_utf8()
	print("Response body: ", body_text)
	var data = JSON.parse_string(body_text)

	if response_code != 200 and response_code != 201:
		status_label.text = "Server error: " + str(response_code)
		if data is Dictionary and data.has("error"):
			status_label.text = str(data["error"])
		return

	if data == null or not (data is Dictionary):
		status_label.text = "Invalid server response"
		print("Failed to parse JSON. Body was: ", body_text)
		return

	Global.player_id = str(data.get("player_id", ""))
	Global.player_name = str(data.get("nickname", name_input.text.strip_edges()))
	status_label.text = "Score submitted!"

	print("Player synced:", Global.player_name, "ID =", Global.player_id)

	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_file("res://scenes/leaderboard.tscn")

func _on_skip_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

func _is_valid_nickname(player_name: String) -> bool:
	if player_name.length() < 3 or player_name.length() > 5:
		return false

	for character in player_name:
		var ascii_value = character.unicode_at(0)
		if ascii_value < 65 or ascii_value > 90:
			return false

	return true
