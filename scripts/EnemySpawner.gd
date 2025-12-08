extends Node2D

# Export variables for easy tweaking in the editor
@export var enemy_scenes: Array[PackedScene] = []  # Array of enemy scenes to spawn
@export var spawn_interval: float = 2.0  # Time between spawns in seconds
@export var spawn_distance: float = 600.0  # Distance from player to spawn (outside camera)
@export var max_enemies: int = 10  # Maximum enemies at once

var spawn_timer: float = 0.0
var player: Node2D
var camera: Camera2D

func _ready() -> void:
	# Load default enemy scenes if not set in editor
	if enemy_scenes.is_empty():
		enemy_scenes = [
			load("res://scenes/enemies/meteor.tscn") as PackedScene,
			load("res://scenes/enemies/asteroid.tscn") as PackedScene,
			load("res://scenes/enemies/Alien.tscn") as PackedScene
		]
	
	# Get player reference
	player = get_tree().get_first_node_in_group("player")
	if player == null:
		push_error("EnemySpawner: Player not found!")
	
	# Get camera reference
	camera = player.get_node("Camera2D") if player and player.has_node("Camera2D") else null
	if camera == null:
		push_error("EnemySpawner: Camera2D not found on player!")
	
	# Start spawning immediately
	spawn_timer = spawn_interval

func _process(delta: float) -> void:
	if player == null:
		return
	
	# Count current enemies
	var current_enemies = get_tree().get_nodes_in_group("enemies").size()
	
	# Only spawn if we haven't reached max enemies
	if current_enemies < max_enemies:
		spawn_timer -= delta
		
		if spawn_timer <= 0.0:
			# Get how many enemies to spawn based on game progress
			var spawn_count = Global.get_enemy_spawn_count()
			
			# Spawn the calculated number of enemies
			for i in range(spawn_count):
				spawn_enemy_around_player()
			
			spawn_timer = spawn_interval

func spawn_enemy_around_player() -> void:
	if enemy_scenes.is_empty() or player == null:
		return
	
	# Get camera viewport bounds
	var viewport_size = get_viewport().get_visible_rect().size
	var zoom = camera.zoom if camera else Vector2.ONE
	var camera_size = viewport_size / zoom
	
	# Calculate spawn position
	var player_pos = player.global_position
	var angle = randf() * TAU  # Random angle in radians (0 to 2π)
	
	# Weighted random selection for enemy types
	# Spawn rates: Meteors (50%), Asteroids (30%), Aliens (20%)
	var random_value = randf()
	var selected_enemy_scene: PackedScene
	
	# Find enemy scenes by their paths
	var meteor_scene: PackedScene = null
	var asteroid_scene: PackedScene = null
	var alien_scene: PackedScene = null
	
	for scene in enemy_scenes:
		var path = scene.resource_path.to_lower()
		if "meteor" in path:
			meteor_scene = scene
		elif "asteroid" in path:
			asteroid_scene = scene
		elif "alien" in path:
			alien_scene = scene
	
	# Select based on weighted probability
	if random_value < 0.5:
		# Meteors: 50% chance (0.0 - 0.5)
		selected_enemy_scene = meteor_scene if meteor_scene else enemy_scenes[0]
	elif random_value < 0.8:
		# Asteroids: 30% chance (0.5 - 0.8)
		selected_enemy_scene = asteroid_scene if asteroid_scene else enemy_scenes[1] if enemy_scenes.size() > 1 else enemy_scenes[0]
	else:
		# Aliens: 20% chance (0.8 - 1.0)
		selected_enemy_scene = alien_scene if alien_scene else enemy_scenes[2] if enemy_scenes.size() > 2 else enemy_scenes[0]
	
	# Check if this is an Alien - aliens should spawn closer (within camera view)
	# Check by scene path or node name
	var scene_path = selected_enemy_scene.resource_path
	var is_alien = "Alien" in scene_path or "alien" in scene_path.to_lower()
	
	var enemy = selected_enemy_scene.instantiate()
	
	var spawn_position: Vector2
	if is_alien:
		# Aliens spawn within camera view but around the player
		# Spawn at a distance that's visible but not too close
		var min_distance = 100.0  # Minimum distance from player
		var max_distance = min(camera_size.x, camera_size.y) * 0.4  # Within 40% of camera size
		var alien_distance = randf_range(min_distance, max_distance)
		var spawn_offset = Vector2(cos(angle), sin(angle)) * alien_distance
		spawn_position = player_pos + spawn_offset
	else:
		# Meteors and Asteroids spawn outside camera view
		var margin = 50.0
		var spawn_distance_with_margin = max(spawn_distance, (camera_size.length() / 2) + margin)
		var spawn_offset = Vector2(cos(angle), sin(angle)) * spawn_distance_with_margin
		spawn_position = player_pos + spawn_offset
	
	# Set position and add to scene
	enemy.position = spawn_position
	get_parent().add_child(enemy)
