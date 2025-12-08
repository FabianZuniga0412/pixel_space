extends Area2D

var player: Node2D

func _ready() -> void:
	# Get player reference
	player = get_tree().get_first_node_in_group("player")
	
	# Connect area entered signal to block bullets
	if not area_entered.is_connected(_on_area_entered):
		area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	# Shield stays behind player (position is relative, so it rotates with player)
	# The shield is a child of player, so it automatically rotates with the player
	pass

func _on_area_entered(area: Area2D) -> void:
	# Check if it's an alien bullet
	var bullet = area.get_parent()
	if bullet and bullet.is_in_group("bullets"):
		# Block the bullet (remove it)
		bullet.queue_free()

