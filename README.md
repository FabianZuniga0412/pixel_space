# 🚀 PixelSpace

Un juego de acción espacial tipo "survival shooter" desarrollado con Godot 4.5. Sobrevive el mayor tiempo posible mientras te atacan diferentes tipos de enemigos, gestiona tu puntería, movilidad y el uso estratégico de tu escudo.

![Godot Version](https://img.shields.io/badge/Godot-4.5-blue)
![License](https://img.shields.io/badge/License-MIT-green)

## 📋 Tabla de Contenidos

- [Características](#-características)
- [Controles](#-controles)
- [Requisitos](#-requisitos)
- [Instalación](#-instalación)
- [Cómo Jugar](#-cómo-jugar)
- [Sistema de Puntuación](#-sistema-de-puntuación)
- [Estructura del Proyecto](#-estructura-del-proyecto)
- [Tecnologías Utilizadas](#-tecnologías-utilizadas)
- [Configuración Avanzada](#-configuración-avanzada)
- [Contribuir](#-contribuir)
- [Licencia](#-licencia)

## ✨ Características

### 🎮 Mecánicas de Juego

- **Sistema de Combate**: Dispara a los enemigos con precisión usando el mouse
- **Sistema de Salud**: 3 vidas, cada impacto reduce tu salud
- **Escudo Protector**: Escudo trasero que bloquea balas de aliens
- **Dificultad Progresiva**: Los enemigos aumentan su velocidad con el tiempo
- **Sistema de Puntuación**: Puntos por tiempo sobrevivido y enemigos destruidos
- **Leaderboard**: Guarda tus mejores puntuaciones en línea

### 👾 Tipos de Enemigos

1. **Meteors** 🌠
   - Rápidos y agresivos
   - Te persiguen directamente
   - Cola de fuego que apunta hacia ti
   - Velocidad aumenta progresivamente

2. **Asteroids** ☄️
   - Más lentos pero resistentes
   - Giran mientras se mueven
   - Velocidad aumenta con el tiempo

3. **Aliens** 👽
   - Permanecen en posición fija
   - Giran lentamente apuntando hacia ti
   - Disparan balas rojas (solo sus balas te dañan)
   - Sus balas aceleran con el tiempo

### 🎯 Características Técnicas

- Sistema de spawn inteligente de enemigos
- Animaciones de explosión
- Sistema de invulnerabilidad temporal
- Menú de pausa
- UI en tiempo real (tiempo, enemigos destruidos, puntuación)
- Integración con API para leaderboard

## 🎮 Controles

| Acción | Control |
|--------|---------|
| **Rotar nave** | Mover mouse |
| **Disparar** | Click derecho o Barra espaciadora |
| **Pausar** | ESC |

## 💻 Requisitos

- **Godot Engine**: 4.5 o superior
- **Sistema Operativo**: Windows, macOS, o Linux
- **RAM**: Mínimo 512 MB
- **GPU**: Compatible con OpenGL 3.3

## 📦 Instalación

1. **Clonar el repositorio**
   ```bash
   git clone https://github.com/tu-usuario/pixel_space.git
   cd pixel_space
   ```

2. **Abrir en Godot**
   - Abre Godot Engine 4.5
   - Haz clic en "Import" e importa el proyecto
   - Selecciona el archivo `project.godot`

3. **Ejecutar el juego**
   - Presiona F5 o haz clic en el botón "Play" en el editor
   - O exporta el proyecto para tu plataforma deseada

## 🎯 Cómo Jugar

### Objetivo
Sobrevive el mayor tiempo posible mientras te atacan diferentes tipos de enemigos. Gestiona tu puntería, movilidad y el uso adecuado del escudo para mantenerte con vida.

### Estrategias

- **Mantente en movimiento**: Quedarte quieto te hace un blanco fácil
- **Prioriza Meteors**: Son los más rápidos y peligrosos
- **Usa el escudo estratégicamente**: Gira tu nave para protegerte de las balas de aliens
- **Destruye Aliens primero**: No pueden moverse, así que son objetivos fáciles
- **Controla el ángulo**: La rotación de tu nave es tan importante como disparar

### Sistema de Dificultad

- Los **Meteors** y **Asteroids** aumentan su velocidad cada 15 segundos
- Alcanzan su velocidad máxima después de 2 minutos de juego
- Las balas de **Aliens** empiezan lentas y aceleran progresivamente

## 🏆 Sistema de Puntuación

El sistema de puntuación se calcula de la siguiente manera:

```
Puntuación = (Tiempo sobrevivido en segundos) + (Enemigos destruidos × 10)
```

- **1 punto** por cada segundo sobrevivido
- **10 puntos** por cada enemigo destruido

Al finalizar la partida, puedes ingresar tu nombre y subir tu puntuación al leaderboard.

## 📁 Estructura del Proyecto

```
pixel_space/
├── assets/              # Recursos del juego
│   ├── BackGround/      # Fondos y estrellas
│   ├── Enemies/         # Sprites de enemigos
│   ├── Explosions/     # Animaciones de explosión
│   ├── Player/          # Sprites del jugador
│   └── UI/              # Elementos de interfaz
├── scenes/              # Escenas de Godot
│   ├── enemies/         # Escenas de enemigos
│   ├── bullet.tscn      # Bala de alien
│   ├── explosion.tscn   # Animación de explosión
│   ├── GameUI.tscn      # UI del juego
│   ├── how_to_play.tscn # Pantalla de instrucciones
│   ├── leaderboard.tscn # Tabla de puntuaciones
│   ├── login.tscn       # Pantalla de game over
│   ├── main_menu.tscn   # Menú principal
│   ├── main.tscn        # Escena principal del juego
│   ├── pause_menu.tscn  # Menú de pausa
│   ├── player_bullet.tscn # Bala del jugador
│   └── player.tscn      # Nave del jugador
├── scripts/             # Scripts GDScript
│   ├── Alien.gd         # Lógica de aliens
│   ├── Asteroid.gd      # Lógica de asteroides
│   ├── Bullet.gd        # Lógica de balas de aliens
│   ├── EnemySpawner.gd  # Sistema de spawn de enemigos
│   ├── Explosion.gd     # Lógica de explosiones
│   ├── GameUI.gd        # Controlador de UI
│   ├── Global.gd        # Singleton global (configuración)
│   ├── HowToPlay.gd     # Controlador de instrucciones
│   ├── Leaderboard.gd    # Sistema de leaderboard
│   ├── Login.gd         # Sistema de login/puntuación
│   ├── MainMenu.gd      # Controlador del menú principal
│   ├── Meteor.gd        # Lógica de meteoros
│   ├── PauseMenu.gd     # Controlador de pausa
│   ├── Player.gd        # Lógica del jugador
│   ├── PlayerBullet.gd  # Lógica de balas del jugador
│   └── Shield.gd        # Lógica del escudo
├── project.godot       # Configuración del proyecto
└── README.md           # Este archivo
```

## 🛠️ Tecnologías Utilizadas

- **Godot Engine 4.5**: Motor de juego
- **GDScript**: Lenguaje de programación
- **HTTPRequest**: Para comunicación con API del leaderboard
- **Particle System**: Para efectos visuales de fondo

## ⚙️ Configuración Avanzada

Puedes modificar los parámetros de dificultad en `scripts/Global.gd`:

```gdscript
# Velocidad de enemigos
var asteroid_base_speed: float = 80.0      # Velocidad inicial
var asteroid_max_speed: float = 500.0      # Velocidad máxima
var speed_increase_interval: float = 15.0  # Intervalo de aumento (segundos)
var time_to_max_speed: float = 120.0       # Tiempo para alcanzar máximo (segundos)

# Velocidad de rotación de aliens
var alien_rotation_speed: float = 1.0      # Radianes por segundo
```

### Parámetros del Jugador

En `scripts/Player.gd` puedes modificar:

```gdscript
@export var max_health: int = 3           # Vidas del jugador
@export var speed: float = 200.0          # Velocidad de movimiento
@export var shoot_cooldown: float = 0.3    # Tiempo entre disparos
@export var bullet_speed: float = 500.0   # Velocidad de las balas
```

## 🤝 Contribuir

Las contribuciones son bienvenidas! Si quieres contribuir:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

### Áreas de Mejora

- [ ] Más tipos de enemigos
- [ ] Power-ups y mejoras
- [ ] Diferentes niveles o modos de juego
- [ ] Mejoras visuales y efectos de partículas
- [ ] Sistema de sonido y música
- [ ] Logros y estadísticas

## 📝 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 👨‍💻 Autor

Desarrollado como proyecto de aprendizaje de Godot Engine.

---

**¡Disfruta del juego y buena suerte sobreviviendo en el espacio!** 🚀✨
