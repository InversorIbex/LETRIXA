He auditado la BD entera. La respuesta corta: casi todas las limpiezas ya estaban escritas en SQL desde hace meses, pero nada las ejecuta. pg_cron no está disponible en tu tier de Supabase, y la limpieza que hacía la app (borrar salas >24h al crear/unirse a sala) falla en silencio desde la migración 018, que por seguridad quitó el permiso DELETE al rol anónimo sobre game_rooms — el catch solo hace debugPrint, así que nunca lo viste. Por eso tienes salas "waiting" desde el 26 de diciembre.

Respuestas tabla por tabla (recuentos verificados en vivo vía REST):

┌───────────────────────────────────────┬───────────────────────────────────────────────────────┬───────────────────────────────────────┐
│                 Tabla                 │                        Estado                         │          ¿Se puede limpiar?           │
├───────────────────────────────────────┼───────────────────────────────────────────────────────┼───────────────────────────────────────┤
│ player_words (857)                    │ Solo se lee durante la partida en curso; las stats    │ Sí: cae en cascada al borrar su sala  │
│                                       │ del jugador son locales                               │                                       │
├───────────────────────────────────────┼───────────────────────────────────────────────────────┼───────────────────────────────────────┤
│ game_rooms (103: 56 waiting, 24       │ La más antigua es de 2025-12-26                       │ Sí: 'finished' o >24h, como ya        │
│ finished, 23 playing)                 │                                                       │ preveía la migración 017              │
├───────────────────────────────────────┼───────────────────────────────────────────────────────┼───────────────────────────────────────┤
│ game_rounds (81) / room_players (159) │ Hijas de las salas                                    │ Sí, junto con la sala                 │
├───────────────────────────────────────┼───────────────────────────────────────────────────────┼───────────────────────────────────────┤
│ daily_game_counts                     │ Solo se consulta el día en curso (límite diario free) │ Sí: >2 días (la migración 007 ya lo   │
│                                       │                                                       │ contemplaba)                          │
├───────────────────────────────────────┼───────────────────────────────────────────────────────┼───────────────────────────────────────┤
│ daily_scores (161)                    │ El único consumidor es el ranking "Reto · 7 días" de  │ Sí: retengo 30 días por margen        │
│                                       │ get-rankings                                          │                                       │
├───────────────────────────────────────┼───────────────────────────────────────────────────────┼───────────────────────────────────────┤
│ custom_leagues / _members             │ Al cerrarse, close_custom_league ya archiva           │ Sí: finalizadas hace >30 días (el     │
│                                       │ rank/score/insignia en custom_league_history          │ histórico se conserva siempre)        │
├───────────────────────────────────────┼───────────────────────────────────────────────────────┼───────────────────────────────────────┤
│ custom_league_history /               │ Son el archivo permanente de insignias                │ No borrar — y son diminutas           │
│ league_history                        │                                                       │                                       │
├───────────────────────────────────────┼───────────────────────────────────────────────────────┼───────────────────────────────────────┤
│ ranking_daily_challenge               │ Es una VIEW, no almacena nada                         │ Nada que optimizar                    │
├───────────────────────────────────────┼───────────────────────────────────────────────────────┼───────────────────────────────────────┤
│ submission_rate_limits                │ Anti-abuso, solo días recientes                       │ Sí: >7 días (función de 018 que       │
│                                       │                                                       │ tampoco se llamaba)                   │
├───────────────────────────────────────┼───────────────────────────────────────────────────────┼───────────────────────────────────────┤
│ duels                                 │ Ya cubierto: el workflow expire-duels purga a diario  │ Nada que hacer                        │
└───────────────────────────────────────┴───────────────────────────────────────────────────────┴───────────────────────────────────────┘

Lo que he creado:

1. supabase/migrations/031_db_janitor.sql — un RPC db_janitor() que unifica todas esas purgas y devuelve un JSON con cuántas filas borró de cada tabla. Borra las hijas de las salas explícitamente (en room_players/game_rounds, del esquema original, el CASCADE no está garantizado) y solo puede ejecutarlo el service_role.
2. .github/workflows/db-janitor.yml — lo ejecuta a diario a la 01:45 UTC, mismo patrón y mismos secrets que tus 3 workflows existentes (expire-duels, etc.), así que no hay que configurar nada nuevo en GitHub.

Para activarlo: pega la migración 031 en el SQL Editor del dashboard (junto con la 030 del cierre de temporada, que sigue pendiente) y haz commit+push del workflow para que GitHub lo programe. Si quieres ver el efecto inmediato, tras aplicar la migración lanza el workflow a mano (pestaña Actions → "DB janitor" → Run workflow) o ejecuta SELECT db_janitor(); en el SQL Editor: debería borrar ~80 salas con sus ~850 palabras de golpe.

Para tranquilidad: 857 filas son ~100 KB; el free tier son 500 MB de BD, así que no había riesgo inminente — pero con esto la BD queda en estado estacionario y no crecerá con los usuarios salvo lo que de verdad es histórico (jugadores, insignias, ligas archivadas).
