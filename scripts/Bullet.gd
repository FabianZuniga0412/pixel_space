extends CharacterBody2D

@export var base_speed: float = 100.0  # Starting speed (slow)
@export var max_speed: float = 300.0  # Maximum speed
@export var speed_increase_rate: float = 50.0  # Speed increase per second
@export var damage: int = 5

var direction: Vector2
var player: Node2D
var current_speed: float
var time_alive: float = 0.0

func _ready() -> void:
	# Add to bullets group
	add_to_group("bullets")
	
	# Get player reference
	player = get_tree().get_first_node_in_group("player")
	
	# Initialize speed (start slow)
	current_speed = base_speed
	
	# Get Area2D node (should be set up in scene)
	var area = $Area2D
	if area:
		# Connect signal to detect player collision if not already connected
		if not area.body_entered.is_connected(_on_body_entered):
			area.body_entered.connect(_on_body_entered)

func _physics_process(delta: float) -> void:
	# Increase speed over time (gradually accelerate)
	time_alive += delta
	current_speed = min(base_speed + (speed_increase_rate * time_alive), max_speed)
	
	# Move in the set direction
	velocity = direction * current_speed
	move_and_slide()
	
	# Remove bullet if it goes too far from player (cleanup)
	if player != null:
		var distance_from_player = global_position.distance_to(player.global_position)
		if distance_from_player > 1000.0:
			queue_free()

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		# The player's Area2D will handle the collision
		# Just remove the bullet
		queue_free()

func set_direction(new_direction: Vector2) -> void:
	direction = new_direction.normalized()
	# Rotate bullet to face direction
	rotation = direction.angle()

func get_damage() -> int:
	return damage
