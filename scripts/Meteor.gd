extends CharacterBody2D

@export var base_speed: float = 100.0  # Velocidad base (se actualiza dinámicamente)
@export var damage: int = 10

var player: Node2D
var direction: Vector2
var animated_sprite: AnimatedSprite2D

func _ready() -> void:
	# Get player reference
	player = get_tree().get_first_node_in_group("player")
	
	if player == null:
		push_error("Meteor: Player not found!")
		return
	
	# Get reference to AnimatedSprite2D
	animated_sprite = $AnimatedSprite2D
	if animated_sprite == null:
		push_error("Meteor: AnimatedSprite2D not found!")
		return
	
	# Play the "Moving" animation
	animated_sprite.play("Moving")
	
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
	
	# Rotate to face the player (fire pointing toward player)
	rotation = direction.angle() + PI
	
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
	
	# Check if meteor is close enough to player (collision detection)
	var distance_to_player = global_position.distance_to(player.global_position)
	var collision_threshold = 20.0  # Adjust based on your collision shapes
	
	if distance_to_player < collision_threshold:
		# Meteor touched player - disappear
		# The player's collision handler will spawn the explosion
		queue_free()
