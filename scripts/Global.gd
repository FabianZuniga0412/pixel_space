extends Node

var player_id: int = -1
var player_name: String = ""
var final_score: int = 0
var time_survived: float = 0.0
var enemies_destroyed: int = 0

# Enemy speed progression system
# FÁCIL DE MODIFICAR - Cambia estos valores según necesites:
var asteroid_base_speed: float = 80.0  # Velocidad inicial de los asteroides y meteoros
var asteroid_max_speed: float = 500.0  # Velocidad máxima que alcanzarán
var speed_increase_interval: float = 15.0  # Cada cuántos segundos aumenta (15 segundos)
var time_to_max_speed: float = 120.0  # Tiempo en segundos para llegar al máximo (2 minutos = 120s)

# Alien rotation speed (FÁCIL DE MODIFICAR)
var alien_rotation_speed: float = 1.0  # Velocidad de rotación de los aliens (radianes por segundo)

var game_start_time: float = 0.0
var current_asteroid_speed: float = 80.0

func get_asteroid_speed() -> float:
	# Calcula la velocidad actual basada en el tiempo transcurrido
	if game_start_time == 0.0:
		return asteroid_base_speed
	
	var elapsed_time = Time.get_ticks_msec() / 1000.0 - game_start_time
	
	# Si ya pasó el tiempo máximo, devuelve la velocidad máxima
	if elapsed_time >= time_to_max_speed:
		return asteroid_max_speed
	
	# Calcula cuántos incrementos han pasado
	var increments_passed = int(elapsed_time / speed_increase_interval)
	var total_increments = int(time_to_max_speed / speed_increase_interval)
	
	# Calcula la velocidad actual (interpolación lineal)
	var speed_range = asteroid_max_speed - asteroid_base_speed
	var progress = float(increments_passed) / float(total_increments)
	current_asteroid_speed = asteroid_base_speed + (speed_range * progress)
	
	return current_asteroid_speed

func start_game() -> void:
	game_start_time = Time.get_ticks_msec() / 1000.0
	current_asteroid_speed = asteroid_base_speed
