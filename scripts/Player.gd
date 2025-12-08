extends CharacterBody2D

@export var max_health: int = 3  # Player dies after 3 hits
@export var speed: float = 200.0
@export var explosion_scene: PackedScene  # Assign in editor
@export var player_bullet_scene: PackedScene  # Assign in editor
@export var shoot_cooldown: float = 0.3  # Time between shots
@export var bullet_speed: float = 500.0

var health: int
var invulnerable: bool = false
var invulnerability_duration: float = 1.0
var invulnerability_timer: float = 0.0
var shoot_timer: float = 0.0

signal health_changed(new_health: int)
signal player_died

func _ready() -> void:
	health = max_health
	health_changed.emit(health)
	
	# Load explosion scene if not set in editor
	if explosion_scene == null:
		explosion_scene = load("res://scenes/explosion.tscn") as PackedScene
	
	# Load player bullet scene if not set in editor
	if player_bullet_scene == null:
		player_bullet_scene = load("res://scenes/player_bullet.tscn") as PackedScene

func _process(delta: float) -> void:
	# Handle invulnerability timer
	if invulnerable:
		invulnerability_timer -= delta
		if invulnerability_timer <= 0.0:
			invulnerable = false
			modulate = Color.WHITE  # Reset visual feedback
	
	# Handle shooting cooldown
	if shoot_timer > 0.0:
		shoot_timer -= delta
	
	# Rotate player to face mouse
	rotate_toward_mouse()
	
	# Handle shooting with spacebar (only if not paused)
	if not get_tree().paused:
		if Input.is_action_just_pressed("shoot") and shoot_timer <= 0.0:
			shoot()

func _unhandled_input(event: InputEvent) -> void:
	# Handle right mouse button click directly (button_index 2 = right click)
	# Only process if game is not paused
	if get_tree().paused:
		return
		
	if event is InputEventMouseButton:
		if event.button_index == 2 and event.pressed and shoot_timer <= 0.0:
			shoot()
			get_viewport().set_input_as_handled()

func rotate_toward_mouse() -> void:
	# Get mouse position in world coordinates
	var mouse_pos = get_global_mouse_position()
	var direction_to_mouse = (mouse_pos - global_position).normalized()
	
	# Calculate angle and rotate player
	var angle = direction_to_mouse.angle()
	rotation = angle + PI / 2  # Adjust offset based on sprite orientation

func shoot() -> void:
	if player_bullet_scene == null:
		return
	
	# Reset shoot timer
	shoot_timer = shoot_cooldown
	
	# Calculate direction toward mouse (where player is facing)
	var mouse_pos = get_global_mouse_position()
	var direction = (mouse_pos - global_position).normalized()
	
	# Spawn bullet from the specified position (0, -20) in local coordinates
	# Transform the local position to world coordinates using the player's transform
	var local_spawn_pos = Vector2(0, -20)
	var world_spawn_pos = to_global(local_spawn_pos)
	
	# Instantiate bullet
	var bullet = player_bullet_scene.instantiate()
	bullet.global_position = world_spawn_pos
	bullet.set_direction(direction)
	
	# Add to scene tree
	get_tree().current_scene.add_child(bullet)

func take_damage(damage: int, damage_direction: Vector2 = Vector2.ZERO, hit_position: Vector2 = Vector2.ZERO) -> void:
	if invulnerable:
		return
	
	health -= damage
	health = max(0, health)
	health_changed.emit(health)
	
	# Visual feedback for taking damage (flash effect, but keep ship visible)
	modulate = Color.RED
	invulnerable = true
	invulnerability_timer = invulnerability_duration
	
	# Spawn explosion at hit position (or player position if not specified)
	var explosion_pos = hit_position if hit_position != Vector2.ZERO else global_position
	spawn_explosion(damage_direction, explosion_pos)
	
	if health <= 0:
		die()

func spawn_explosion(damage_direction: Vector2, position: Vector2) -> void:
	if explosion_scene == null:
		return
	
	# Instantiate the explosion
	var explosion = explosion_scene.instantiate()
	
	# Position it at the specified position (hit location)
	explosion.global_position = position
	
	# Set the rotation based on damage direction
	if damage_direction != Vector2.ZERO:
		explosion.set_damage_direction(damage_direction)
	
	# Add to scene tree (add to the main scene, not as child of player)
	get_tree().current_scene.add_child(explosion)

func die() -> void:
	player_died.emit()
	# Save game stats to Global
	var ui = get_tree().get_first_node_in_group("game_ui")
	if ui and ui.has_method("get_game_stats"):
		var stats = ui.get_game_stats()
		Global.final_score = stats.score
		Global.time_survived = stats.time
		Global.enemies_destroyed = stats.enemies
	
	# Go to name input scene (game over)
	get_tree().change_scene_to_file("res://scenes/login.tscn")

func _on_area_2d_body_entered(body: Node2D) -> void:
	if body.is_in_group("enemies"):
		# Calculate direction from enemy to player (damage direction)
		var damage_direction = (global_position - body.global_position).normalized()
		
		# Calculate hit position (point of contact between enemy and player)
		var hit_position = (global_position + body.global_position) / 2.0
		
		# Take damage with direction information and hit position
		take_damage(10, damage_direction, hit_position)  # Adjust damage amount as needed

func _on_area_2d_area_entered(area: Area2D) -> void:
	# Check for bullets (bullets use Area2D)
	var bullet = area.get_parent()
	if bullet and bullet.is_in_group("bullets"):
		# Calculate direction from bullet to player (damage direction)
		var damage_direction = (global_position - bullet.global_position).normalized()
		
		# Calculate hit position (point of contact between bullet and player)
		var hit_position = (global_position + bullet.global_position) / 2.0
		
		# Get damage from bullet if it has a damage property
		var bullet_damage = 5
		if bullet.has_method("get_damage"):
			bullet_damage = bullet.get_damage()
		elif "damage" in bullet:
			bullet_damage = bullet.damage
		
		# Take damage with direction information and hit position
		take_damage(bullet_damage, damage_direction, hit_position)
		
		# Remove the bullet
		bullet.queue_free()
