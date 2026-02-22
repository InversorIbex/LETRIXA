# GAME_DESIGN

## Modos de juego

### Análisis

- `PracticeScreen` implementa 3 modos:
  - `classic`: timer por tamaño de tablero (`4x4=60s`, `5x5=90s`, `6x6=120s`), bonus words, 1 pista.
  - `infinite`: sin límite práctico de tiempo (`_timeRemaining = 999999`), permite generar nuevo tablero.
  - `explorer`: calcula palabras posibles por longitud (3..7+) y permite cerrar partida manualmente.
- `DailyChallengeScreen`:
  - tablero `6x6`, palabra objetivo de 7 letras, 5 intentos máximos.
  - evaluación estilo Wordle (`correct/present/wrong`) y share con grid emoji.
- Multijugador:
  - flujo `create/join -> waiting_room -> game -> results`.
  - rondas máximas: `GameConfig.maxRounds = 5`.

### Estado Actual

✅ Modos diferenciados y funcionales

⚠️ Reglas y UX mezcladas dentro de pantallas muy grandes

⚠️ Flujo daily challenge depende de ancestro `MainScreenState` para volver a Home

### Recomendaciones

1. Externalizar reglas de cada modo a servicios de dominio.
2. Unificar retorno a Home con navegación por ruta, no por `findAncestorStateOfType`.
3. Crear tests por modo (timers, scoring, finalización).

## Sistema de puntuación

### Análisis

- Regla base central (`GameService.calculateScore`): `puntos = longitud - 2` para palabras de longitud >= 3.
- En práctica, validación usa la misma regla (`word.length - 2`).
- Bonus words (modo clásico): puntos extra decrecientes según letras reveladas.
- En multijugador se acumulan puntos por palabras registradas por jugador y ronda.

### Estado Actual

✅ Fórmula de score simple y consistente en core

⚠️ Duplicación de fórmula en pantallas y servicios

### Recomendaciones

1. Centralizar todo cálculo de score (base + bonus + multiplicadores) en un único servicio.
2. Añadir pruebas unitarias de score por longitudes y bonus.
3. Documentar explícitamente score final por modo.

## Sistema de logros

### Análisis

- `AchievementService` define 56 logros.
- Categorías efectivas usadas:
  - `words`: 33
  - `social`: 9
  - `dailyChallenge`: 14
- Persistencia: `SharedPreferences` (`achievements`, `pending_achievements`) + cache en memoria.
- Cálculo de progreso se alimenta de `StatsService` y `DailyChallengeService`.

### Estado Actual

✅ Sistema amplio con niveles (`PlayerLevel`) y puntos acumulables

⚠️ IDs de logros inconsistentes en algunas pantallas (`long_word`, `multiplayer_winner`, `word_master`)

⚠️ Comentario interno dice “80+ logros” pero el código define 56

### Recomendaciones

1. Definir catálogo de IDs como constantes compartidas.
2. Validar en CI llamadas a `updateProgress(id)` contra IDs reales.
3. Corregir documentación interna para reflejar conteo real.

## Premium / freemium

### Análisis

- No existe `premium_service.dart`.
- No hay dependencia de IAP ni lógica real de suscripción/pago.
- Solo hay iconografía “premium” en UI.

### Estado Actual

❌ No hay sistema premium implementado

### Recomendaciones

1. Definir alcance real (free vs premium) antes de exponer UI de premium.
2. Si habrá compras, integrar `in_app_purchase` con backend de validación.
3. Ocultar/retirar affordances premium hasta implementación real.

## Audio y hápticos

### Análisis

- Audio: `AudioService` con dos `AudioPlayer` (efectos y fondo).
- Sonidos declarados en assets: `tap`, `success`, `error`, `celebration`.
- Hápticos: `HapticService` existe, pero actualmente todos sus métodos son no-op.

### Estado Actual

✅ Integración de audio configurable por settings

❌ Se llaman sonidos no existentes (`victory`, `game_over`) en `results_screen.dart`

⚠️ Hápticos “simulados” sin implementación real

### Recomendaciones

1. Alinear nombres de audio usados con assets reales.
2. Implementar `HapticService` con paquete compatible y feature flag.
3. Añadir fallback silencioso con logging estructurado cuando falte un asset.
