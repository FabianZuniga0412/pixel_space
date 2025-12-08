extends CharacterBody2D

@export var rotation_speed: float = 1.0  # Rotation speed in radians per second (se puede modificar en Global)
@export var shoot_interval: float = 2.0  # Time between shots
@export var bullet_scene: PackedScene
@export var bullet_speed: float = 300.0

var player: Node2D
var shoot_timer: float = 0.0
var animated_sprite: AnimatedSprite2D

func _ready() -> void:
	# Get player reference
	player = get_tree().get_first_node_in_group("player")
	
	if player == null:
		push_error("Alien: Player not found!")
		return
	
	# Add to enemies group so player bullets can destroy them
	# Aliens don't collide with player body, but can be shot
	add_to_group("enemies")
	
	# Obtener velocidad de rotación desde Global (FÁCIL DE MODIFICAR)
	rotation_speed = Global.alien_rotation_speed
	
	# Get reference to AnimatedSprite2D
	animated_sprite = $AnimatedSprite2D
	if animated_sprite:
		animated_sprite.play("default")
	
	# Load bullet scene if not set in editor
	if bullet_scene == null:
		bullet_scene = load("res://scenes/bullet.tscn") as PackedScene
	
	# Start shooting timer
	shoot_timer = shoot_interval

func _physics_process(delta: float) -> void:
	if player == null:
		return
	
	# Rotate around itself
	rotation += rotation_speed * delta
	
	# Update shooting timer
	shoot_timer -= delta
	if shoot_timer <= 0.0:
		shoot_at_player()
		shoot_timer = shoot_interval

func shoot_at_player() -> void:
	if bullet_scene == null or player == null:
		return
	
	# Calculate direction to player
	var to_player = player.global_position - global_position
	var direction = to_player.normalized()
	
	# Instantiate bullet
	var bullet = bullet_scene.instantiate()
	bullet.global_position = global_position
	bullet.set_direction(direction)
	
	# Add to scene tree
	get_tree().current_scene.add_child(bullet)

