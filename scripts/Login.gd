extends Control

@onready var name_input = $NameInput
@onready var status_label = $StatusLabel
@onready var game_over_label: Label = $GameOverLabel

var api_url = "https://pixelspace-api-e6a0eucqcnbugme5.mexicocentral-01.azurewebsites.net"  # Cambiar cuando subas tu servidor

func _ready():
	# Check if signals are already connected (from .tscn file)
	if not $LoginButton.pressed.is_connected(_on_login_pressed):
		$LoginButton.pressed.connect(_on_login_pressed)
	
	if has_node("SkipButton"):
		var skip_button = $SkipButton
		# Only connect if not already connected (may be connected in .tscn)
		if not skip_button.pressed.is_connected(_on_skip_pressed):
			skip_button.pressed.connect(_on_skip_pressed)
	
	# Configurar input para solo mayúsculas
	name_input.text_changed.connect(_on_name_changed)
	
	# Show game over stats if coming from game
	if Global.final_score > 0:
		var stats_text = "Score: %d\nTime: %.1fs\nEnemies: %d" % [
			Global.final_score,
			Global.time_survived,
			Global.enemies_destroyed
		]
		game_over_label.text = "GAME OVER\n\n" + stats_text
		# Make sure name input is visible
		name_input.visible = true
		name_input.editable = true
		name_input.text = ""
	else:
		# If not from game over, hide the game over label
		game_over_label.visible = false

func _on_name_changed(new_text: String) -> void:
	# Convertir a mayúsculas automáticamente
	var upper_text = new_text.to_upper()
	if new_text != upper_text:
		# Solo actualizar si cambió (evitar loop infinito)
		var cursor_pos = name_input.caret_column
		name_input.text = upper_text
		name_input.caret_column = cursor_pos


func _on_login_pressed():
	var player_name = name_input.text.strip_edges()

	if player_name.length() < 3 or player_name.length() > 5:
		status_label.text = "❌ Name must be 3–5 letters"
		return

	status_label.text = "⏳ Connecting..."

	var body = {"name": player_name}
	var json_data = JSON.stringify(body)
	var headers = ["Content-Type: application/json"]

	var http := HTTPRequest.new()
	add_child(http)

	http.request_completed.connect(_on_request_completed)

	var error = http.request(
		api_url + "/player/login",
		headers,
		HTTPClient.METHOD_POST,
		json_data
	)

	if error != OK:
		status_label.text = "❌ Failed to send request"
		return


func _on_request_completed(result, response_code, headers, body):
	# Log para debug
	print("Login request completed:")
	print("  Result: ", result)
	print("  Response code: ", response_code)
	print("  Headers: ", headers)
	
	# Verificar resultado de la conexión (Godot 4)
	# HTTPRequest.RESULT_SUCCESS = 0
	if result != 0:
		var error_msg = "❌ Connection failed: "
		match result:
			1:  # RESULT_CHUNKED_BODY_SIZE_MISMATCH
				error_msg += "Body size mismatch"
			2:  # RESULT_CANT_CONNECT
				error_msg += "Can't connect to server"
			3:  # RESULT_CANT_RESOLVE
				error_msg += "Can't resolve host (check URL)"
			4:  # RESULT_CONNECTION_ERROR
				error_msg += "Connection error"
			5:  # RESULT_TLS_HANDSHAKE_ERROR (antes SSL en Godot 3)
				error_msg += "SSL/HTTPS error"
			6:  # RESULT_NO_RESPONSE
				error_msg += "No response from server"
			7:  # RESULT_BODY_SIZE_LIMIT_EXCEEDED
				error_msg += "Response too large"
			8:  # RESULT_REQUEST_FAILED
				error_msg += "Request failed"
			9:  # RESULT_DOWNLOAD_FILE_CANT_OPEN
				error_msg += "Can't open file"
			10: # RESULT_DOWNLOAD_FILE_WRITE_ERROR
				error_msg += "File write error"
			11: # RESULT_REDIRECT_LIMIT_REACHED
				error_msg += "Too many redirects"
			_:
				error_msg += "Unknown error (" + str(result) + ")"
		status_label.text = error_msg
		print("Error details: ", error_msg)
		return
	
	if response_code != 200:
		var body_text = ""
		if body != null and body.size() > 0:
			body_text = body.get_string_from_utf8()
		status_label.text = "❌ Server error: " + str(response_code)
		print("Response body: ", body_text)
		return

	var body_text = body.get_string_from_utf8()
	print("Response body: ", body_text)
	
	var data = JSON.parse_string(body_text)

	if data == null:
		status_label.text = "❌ Invalid server response"
		print("Failed to parse JSON. Body was: ", body_text)
		return

	# Save player info
	Global.player_id = data["player_id"]
	Global.player_name = data["name"]

	status_label.text = "✔ Welcome " + Global.player_name + "! (ID: " + str(Global.player_id) + ")"

	print("Player logged in:", Global.player_name, "ID =", Global.player_id)
	
	# After login, submit score and go to leaderboard
	submit_score()

func submit_score() -> void:
	# Submit score to leaderboard API
	# Backend expects: { "player_id", "value" }
	var body = {
		"player_id": Global.player_id,
		"value": Global.final_score
	}
	var json_data = JSON.stringify(body)
	var headers = ["Content-Type: application/json"]
	
	print("Submitting score to: ", api_url + "/score/submit")
	print("Data: ", json_data)

	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_score_submitted)
	
	var error = http.request(
		api_url + "/score/submit",
		headers,
		HTTPClient.METHOD_POST,
		json_data
	)
	
	if error != OK:
		status_label.text = "❌ Failed to submit score (error: " + str(error) + ")"
		print("Request error: ", error)
		# Still go to leaderboard even if submission fails
		await get_tree().create_timer(2.0).timeout
		get_tree().change_scene_to_file("res://scenes/leaderboard.tscn")

func _on_score_submitted(result, response_code, headers, body) -> void:
	print("Score submission completed:")
	print("  Result: ", result)
	print("  Response code: ", response_code)
	
	# HTTPRequest.RESULT_SUCCESS = 0 (Godot 4)
	if result != 0:
		var error_msg = "⚠ Connection failed: "
		match result:
			2:  # RESULT_CANT_CONNECT
				error_msg += "Can't connect"
			3:  # RESULT_CANT_RESOLVE
				error_msg += "Can't resolve host"
			5:  # RESULT_TLS_HANDSHAKE_ERROR
				error_msg += "SSL/HTTPS error"
			_:
				error_msg += "Error " + str(result)
		status_label.text = error_msg
	else:
		if response_code == 200:
			status_label.text = "✔ Score submitted!"
		else:
			var body_text = ""
			if body != null and body.size() > 0:
				body_text = body.get_string_from_utf8()
			status_label.text = "⚠ Score may not have been saved (code: " + str(response_code) + ")"
			print("Response body: ", body_text)
	
	# Go to leaderboard after a short delay
	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_file("res://scenes/leaderboard.tscn")

func _on_skip_pressed() -> void:
	# Salir sin submit score
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
