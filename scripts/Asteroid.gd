extends CharacterBody2D

@export var speed: float = 100.0
@export var damage: int = 10

var player: Node2D
var direction: Vector2

func _ready() -> void:
	# Get player reference
	player = get_tree().get_first_node_in_group("player")
	
	if player == null:
		push_error("Asteroid: Player not found!")
		return
	
	# Add to enemies group
	add_to_group("enemies")
	
	# Calculate direction toward player
	update_direction()

func _physics_process(delta: float) -> void:
	if player == null:
		return
	
	# Update direction toward player
	update_direction()
	
	# Move toward player
	velocity = direction * speed
	move_and_slide()
	
	# Rotate slowly as it moves (asteroid spinning)
	rotation += delta * 2.0
	
	# Check for collision with player
	check_player_collision()

func update_direction() -> void:
	if player == null:
		return
	
	var to_player = player.global_position - global_position
	direction = to_player.normalized()

func check_player_collision() -> void:
	if player == null:
		return
	
	# Check if asteroid is close enough to player (collision detection)
	var distance_to_player = global_position.distance_to(player.global_position)
	var collision_threshold = 25.0  # Adjust based on your collision shapes
	
	if distance_to_player < collision_threshold:
		# Asteroid touched player - disappear
		# The player's collision handler will spawn the explosion
		queue_free()

