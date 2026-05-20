# PixelSpace

Juego de accion espacial tipo survival shooter hecho con Godot 4.5.

La rama `godot-web` prepara el proyecto para ejecutarse en navegador e integrarse con Supabase para el leaderboard.

## Estado actual

- Cliente Godot en GDScript
- Export preset `Web` ya presente
- Leaderboard migrado para usar:
  - Supabase Edge Function para `submit-score`
  - Supabase REST API para leer `leaderboard_top_20`
- Backend anterior de Azure/Node dejado solo como referencia historica en `DOCUMENTACION_TECNICA.md`

## Flujo del leaderboard web

1. El jugador termina la partida.
2. Ingresa un nickname de 3 a 5 letras.
3. `Login.gd` envia `nickname` y `score` a la Edge Function `submit-score`.
4. La funcion busca o crea el jugador en `players` y guarda el score en `scores`.
5. `Leaderboard.gd` consulta la vista `leaderboard_top_20`.

## Archivos clave

- `scripts/BackendConfig.gd`: configuracion publica del cliente para Supabase
- `scripts/Login.gd`: submit de score mediante Edge Function
- `scripts/Leaderboard.gd`: lectura del leaderboard desde REST
- `supabase/migrations/001_initial_schema.sql`: schema inicial
- `supabase/functions/submit-score/index.ts`: funcion de backend
- `SUPABASE_WEB_SETUP.md`: guia de configuracion

## Configuracion rapida

1. Crea un proyecto en Supabase.
2. Ejecuta `supabase/migrations/001_initial_schema.sql`.
3. Despliega `supabase/functions/submit-score/index.ts`.
4. Completa `SUPABASE_URL` y `SUPABASE_ANON_KEY` en `scripts/BackendConfig.gd`.
5. Exporta con el preset `Web`.

## Desarrollo local

1. Abre `project.godot` en Godot 4.5 o superior.
2. Configura `scripts/BackendConfig.gd`.
3. Ejecuta el juego desde el editor.
4. Prueba una partida hasta llegar a la pantalla de submit.

## Notas

- Esta etapa no incluye progreso guardado.
- La `anon key` de Supabase puede vivir en el cliente web.
- La `service_role key` debe quedarse solo en la Edge Function.
