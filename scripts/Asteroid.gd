extends CharacterBody2D

@export var base_speed: float = 80.0  # Velocidad base (se actualiza dinámicamente)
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
	
	# Obtener velocidad actual del sistema global
	base_speed = Global.get_asteroid_speed()
	
	# Calculate direction toward player
	update_direction()

func _physics_process(delta: float) -> void:
	if player == null:
		return
	
	# Actualizar velocidad basada en el tiempo del juego
	base_speed = Global.get_asteroid_speed()
	
	# Update direction toward player
	update_direction()
	
	# Move toward player
	velocity = direction * base_speed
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
	# Use a larger threshold to ensure collision is detected
	var distance_to_player = global_position.distance_to(player.global_position)
	var collision_threshold = 30.0  # Increased threshold
	
	if distance_to_player < collision_threshold:
		# Trigger player damage manually to ensure explosion spawns
		var damage_direction = (player.global_position - global_position).normalized()
		var hit_position = (player.global_position + global_position) / 2.0
		if player.has_method("take_damage"):
			player.take_damage(damage, damage_direction, hit_position)
		
		# Remove asteroid immediately (no need for delay)
		queue_free()
