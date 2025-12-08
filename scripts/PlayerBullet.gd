extends CharacterBody2D

@export var speed: float = 500.0
@export var damage: int = 10

var direction: Vector2

func _ready() -> void:
	# Add to player bullets group
	add_to_group("player_bullets")
	
	# Get Area2D node (should be set up in scene)
	var area = $Area2D
	if area:
		# Connect signals if not already connected
		if not area.body_entered.is_connected(_on_body_entered):
			area.body_entered.connect(_on_body_entered)
		if not area.area_entered.is_connected(_on_area_entered):
			area.area_entered.connect(_on_area_entered)

func _physics_process(delta: float) -> void:
	# Move in the set direction
	velocity = direction * speed
	move_and_slide()
	
	# Remove bullet if it goes too far (cleanup)
	if global_position.length() > 2000.0:
		queue_free()

func _on_body_entered(body: Node2D) -> void:
	# Check if hit an enemy
	if body.is_in_group("enemies"):
		# Spawn explosion at enemy position
		spawn_enemy_explosion(body.global_position, body.global_position - global_position)
		# Notify UI of enemy kill
		notify_enemy_kill()
		# Destroy the enemy
		body.queue_free()
		# Remove bullet
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	# Check if hit an enemy (some enemies might use Area2D)
	var enemy = area.get_parent()
	if enemy and enemy.is_in_group("enemies"):
		# Spawn explosion at enemy position
		var damage_direction = (enemy.global_position - global_position).normalized()
		spawn_enemy_explosion(enemy.global_position, damage_direction)
		# Notify UI of enemy kill
		notify_enemy_kill()
		# Destroy the enemy
		enemy.queue_free()
		# Remove bullet
		queue_free()

func spawn_enemy_explosion(position: Vector2, direction: Vector2) -> void:
	# Load explosion scene
	var explosion_scene = load("res://scenes/explosion.tscn") as PackedScene
	if explosion_scene:
		var explosion = explosion_scene.instantiate()
		explosion.global_position = position
		if direction != Vector2.ZERO:
			explosion.set_damage_direction(direction)
		get_tree().current_scene.add_child(explosion)

func notify_enemy_kill() -> void:
	# Find UI and notify it of enemy kill
	var ui = get_tree().get_first_node_in_group("game_ui")
	if ui and ui.has_method("add_enemy_kill"):
		ui.add_enemy_kill()

func set_direction(new_direction: Vector2) -> void:
	direction = new_direction.normalized()
	# Rotate bullet to face direction
	rotation = direction.angle()
