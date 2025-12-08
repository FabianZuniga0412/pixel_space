extends Control

@onready var continue_button: Button = $VBoxContainer/ContinueButton
@onready var exit_button: Button = $VBoxContainer/ExitButton

func _ready() -> void:
	visible = false
	process_mode = Node.PROCESS_MODE_ALWAYS  # Procesar siempre, incluso cuando está pausado
	continue_button.pressed.connect(_on_continue_pressed)
	exit_button.pressed.connect(_on_exit_pressed)

func _unhandled_input(event: InputEvent) -> void:
	# Only handle ESC key, don't interfere with other inputs
	if event.is_action_pressed("ui_cancel"):  # ESC key
		if get_tree().paused:
			# Si está pausado, quitar pausa
			toggle_pause()
		else:
			# Si no está pausado, pausar
			toggle_pause()
		get_viewport().set_input_as_handled()

func toggle_pause() -> void:
	if visible:
		# Unpause
		visible = false
		get_tree().paused = false
	else:
		# Pause
		visible = true
		get_tree().paused = true

func _on_continue_pressed() -> void:
	toggle_pause()

func _on_exit_pressed() -> void:
	get_tree().paused = false
	get_tree().change_scene_to_file("res://scenes/main_menu.tscn")

