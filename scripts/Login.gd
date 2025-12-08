extends Control

@onready var name_input = $NameInput
@onready var status_label = $StatusLabel
@onready var game_over_label: Label = $GameOverLabel

var api_url = "http://localhost:3000"  # Cambiar cuando subas tu servidor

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


func _on_request_completed(_result, response_code, _headers, body):
	if response_code != 200:
		status_label.text = "❌ Server error: " + str(response_code)
		return

	var data = JSON.parse_string(body.get_string_from_utf8())

	if data == null:
		status_label.text = "❌ Invalid server response"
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
	var body = {
		"player_id": Global.player_id,
		"name": Global.player_name,
		"score": Global.final_score,
		"time": Global.time_survived,
		"enemies": Global.enemies_destroyed
	}
	var json_data = JSON.stringify(body)
	var headers = ["Content-Type: application/json"]

	var http := HTTPRequest.new()
	add_child(http)
	http.request_completed.connect(_on_score_submitted)
	
	var error = http.request(
		api_url + "/leaderboard/submit",
		headers,
		HTTPClient.METHOD_POST,
		json_data
	)
	
	if error != OK:
		status_label.text = "❌ Failed to submit score"
		# Still go to leaderboard even if submission fails
		await get_tree().create_timer(2.0).timeout
		get_tree().change_scene_to_file("res://scenes/leaderboard.tscn")

func _on_score_submitted(_result, response_code, _headers, _body) -> void:
	if response_code == 200:
		status_label.text = "✔ Score submitted!"
	else:
		status_label.text = "⚠ Score may not have been saved"
	
	# Go to leaderboard after a short delay
	await get_tree().create_timer(1.5).timeout
	get_tree().change_scene_to_file("res://scenes/leaderboard.tscn")

func _on_skip_pressed() -> void:
	# Salir sin submit score
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")
