extends Control

@onready var name_input = $NameInput
@onready var status_label = $StatusLabel

var api_url = "http://localhost:3000"  # Cambiar cuando subas tu servidor

func _ready():
	$LoginButton.pressed.connect(_on_login_pressed)


func _on_login_pressed():
	var name = name_input.text.strip_edges()

	if name.length() < 3 or name.length() > 5:
		status_label.text = "❌ Name must be 3–5 letters"
		return

	status_label.text = "⏳ Connecting..."

	var body = {"name": name}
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

	# OPTIONAL: move to next scene
	# get_tree().change_scene_to_file("res://scenes/MainMenu.tscn")
