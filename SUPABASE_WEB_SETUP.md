# PixelSpace Web + Supabase Setup

Esta rama (`godot-web`) migra el leaderboard de Azure/Node a Supabase para usar el juego exportado a Web dentro de un portafolio.

## 1. Crear el proyecto en Supabase

1. Crea un proyecto nuevo en Supabase.
2. Copia el `Project URL`.
3. Copia la `anon public key`.
4. Guarda tambien la `service_role key` para desplegar la Edge Function.

## 2. Crear base de datos y vista

1. Abre el SQL Editor de Supabase.
2. Ejecuta el contenido de `supabase/migrations/001_initial_schema.sql`.
3. Verifica que existan:
   - tabla `players`
   - tabla `scores`
   - vista `leaderboard_top_20`

## 3. Desplegar la Edge Function

La funcion esperada es `submit-score` y vive en `supabase/functions/submit-score/index.ts`.

Necesita estos secrets:

- `SUPABASE_URL`
- `SUPABASE_SERVICE_ROLE_KEY`

La funcion recibe:

```json
{
  "nickname": "ABC",
  "score": 120
}
```

Y responde:

```json
{
  "success": true,
  "player_id": "<uuid>",
  "nickname": "ABC",
  "score": 120
}
```

## 4. Configurar el cliente Godot

Edita `scripts/BackendConfig.gd` y completa:

```gdscript
const SUPABASE_URL := "https://your-project-ref.supabase.co"
const SUPABASE_ANON_KEY := "your-anon-key"
```

El cliente usa:

- `functions/v1/submit-score` para registrar jugador y enviar score
- `rest/v1/leaderboard_top_20?select=nickname,score` para leer el leaderboard

## 5. Export Web

El proyecto ya tiene preset `Web` en `export_presets.cfg`.

Para el portafolio:

1. Exporta el juego a Web.
2. Sube los archivos exportados a tu hosting estatico.
3. Embebe el `index.html` del export en tu portafolio o sirvelo como una ruta dedicada.
4. Si usas un dominio propio, verifica que la Edge Function responda con CORS habilitado.

## 6. Flujo esperado

1. El jugador termina la partida.
2. Ingresa nickname de 3 a 5 letras.
3. Godot llama a la Edge Function `submit-score`.
4. La funcion busca o crea el jugador y guarda el score.
5. La escena de leaderboard consulta la vista publica `leaderboard_top_20`.

## 7. Notas

- La documentacion vieja de Azure/Node sigue en `DOCUMENTACION_TECNICA.md` como referencia historica.
- Esta etapa no incluye guardado de progreso.
- La `anon key` de Supabase es publica por diseno; no pongas la `service_role key` en el cliente.
