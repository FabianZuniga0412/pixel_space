extends Node2D

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D

func _ready() -> void:
	if animated_sprite == null:
		push_error("Explosion: AnimatedSprite2D not found!")
		return
	
	# Play the explosion animation
	animated_sprite.play("explode")
	
	# Connect animation finished signal to remove the explosion
	if not animated_sprite.animation_finished.is_connected(_on_animation_finished):
		animated_sprite.animation_finished.connect(_on_animation_finished)
	
	# Backup timer in case animation_finished doesn't fire
	var frame_count = animated_sprite.sprite_frames.get_frame_count("explode")
	var fps = animated_sprite.sprite_frames.get_animation_speed("explode")
	var duration = frame_count / fps
	
	var timer = Timer.new()
	add_child(timer)
	timer.wait_time = duration + 0.1  # Small buffer
	timer.one_shot = true
	timer.timeout.connect(_on_timer_timeout)
	timer.start()

func _on_animation_finished() -> void:
	# Remove the explosion when animation is done
	queue_free()

func _on_timer_timeout() -> void:
	# Backup: Remove the explosion after timer expires
	queue_free()

# Function to set the rotation based on damage direction
func set_damage_direction(damage_direction: Vector2) -> void:
	# Rotate the explosion to face the direction the damage came from
	# The explosion should point toward the player (opposite of damage direction)
	var explosion_direction = -damage_direction  # Opposite of where damage came from
	rotation = explosion_direction.angle()
