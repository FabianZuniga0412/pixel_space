extends CharacterBody2D

@export var max_health: int = 100
@export var speed: float = 200.0
@export var explosion_scene: PackedScene  # Assign in editor

var health: int
var invulnerable: bool = false
var invulnerability_duration: float = 1.0
var invulnerability_timer: float = 0.0

signal health_changed(new_health: int)
signal player_died

func _ready() -> void:
	health = max_health
	health_changed.emit(health)
	
	# Load explosion scene if not set in editor
	if explosion_scene == null:
		explosion_scene = load("res://scenes/explosion.tscn") as PackedScene

func _process(delta: float) -> void:
	# Handle invulnerability timer
	if invulnerable:
		invulnerability_timer -= delta
		if invulnerability_timer <= 0.0:
			invulnerable = false
			modulate = Color.WHITE  # Reset visual feedback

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
	# You can add death logic here (game over screen, etc.)
	print("Player died!")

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
