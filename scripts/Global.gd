extends Node

var player_id: String = ""
var player_name: String = ""
var final_score: int = 0
var time_survived: float = 0.0
var enemies_destroyed: int = 0
var last_submit_succeeded: bool = false
var backend_status_message: String = ""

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

func get_enemy_spawn_count() -> int:
	# Calcula cuántos enemigos deben spawnear basado en el progreso de velocidad
	# La cantidad de enemigos va de la mano con la velocidad
	if game_start_time == 0.0:
		return 1  # Al inicio, spawnea 1 enemigo
	
	var elapsed_time = Time.get_ticks_msec() / 1000.0 - game_start_time
	
	# Si ya pasó el tiempo máximo (velocidad máxima alcanzada), 
	# spawnea de 1 a 3 enemigos aleatoriamente
	if elapsed_time >= time_to_max_speed:
		return randi_range(1, 3)
	
	# Calcula el progreso (0.0 a 1.0) basado en la velocidad
	# Mismo progreso que la velocidad para que vayan de la mano
	var progress = elapsed_time / time_to_max_speed
	
	# Al inicio (progress = 0): spawnea 1 enemigo
	# Progresivamente: aumenta hasta 3 enemigos cuando llega al máximo
	# Interpolación lineal: 1 + (3-1) * progress = 1 + 2*progress
	var spawn_count = 1 + int(2 * progress)
	
	# Asegurar que esté entre 1 y 3 durante la progresión
	return clamp(spawn_count, 1, 3)

func get_spawn_progress() -> float:
	# Retorna el progreso de dificultad (0.0 a 1.0)
	if game_start_time == 0.0:
		return 0.0
	
	var elapsed_time = Time.get_ticks_msec() / 1000.0 - game_start_time
	return clamp(elapsed_time / time_to_max_speed, 0.0, 1.0)
