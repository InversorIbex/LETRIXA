# Desarrollo pendiente — LETRIXA

Ideas y trabajo acordado pero no implementado. Orden sugerido de arriba a abajo.

---

## 1. Temporadas de 90 días (activar de verdad) — PENDIENTE

**Estado actual:** el mecanismo existe (`close_season_manually()`: `season_score = 0`
para todos + `soft_reset_elo()` acerca el ELO un 25% a 1000) pero **nada lo ejecuta**
(el `pg_cron` está comentado, no hay workflow). En la práctica NO se resetea nada.

**A hacer:**
- **Workflow de GitHub** (patrón de `db-janitor.yml`) que llame a `close_season_manually()`
  cada 90 días. Necesita saber cuándo empieza/acaba la temporada (tabla `seasons` o
  fecha fija). Revisar si ya hay tabla de temporadas (migraciones 012/024/025).
- **ELO nunca se resetea** (decisión tomada): es la habilidad permanente. Solo se
  resetea `season_score` (el ranking de puntos de temporada) y se hace el soft-reset
  del ELO (25%). Confirmar que el soft-reset del ELO es lo que queremos, o dejar el
  ELO totalmente intacto y resetear solo puntos.
- **UI: dejar MUY claro** que hay dos escaleras:
  - **Nivel / ELO** = habilidad, permanente (Bronce → Leyenda).
  - **Ranking de temporada (puntos)** = se reinicia cada 90 días. Mostrar días
    restantes de la temporada y "nueva temporada" al reiniciar.

## 2. Reto diario: reset alineado a temporada — PENDIENTE

**Aclaración del usuario:** los puntos del reto **no se resetean cada 7 días** (llevan
meses sin resetearse). Cada 7 días sería demasiado corto. **Deben resetearse al final
de la temporada (90 días)**, junto con el ranking de temporada.

**A hacer:**
- Que el ranking/puntos acumulados del reto diario se reinicien en el cierre de
  temporada (dentro de `close_season_manually` o el mismo workflow).
- **UI: cambiar todo el texto** que insinúe "7 días" o acumulación infinita para que
  refleje "puntos de la temporada actual". Revisar `get-rankings` (el bloque "Reto ·
  7 días") y las pantallas de ranking del reto.

## 3. Logros / registros para el TOP 3 por idioma — PENDIENTE

Al cerrar la temporada, los **3 primeros de cada idioma** (12 idiomas) deben recibir un
**logro/insignia** que quede en sus **estadísticas** (registro permanente, tipo salón de
la fama). Igual para:
- TOP 3 del **ranking de temporada** por idioma.
- (Futuro) ganador del **torneo** (ver abajo).

**A hacer:** mecánica única de insignias con histórico (temporada nº, idioma, puesto).
Guardar en una tabla `season_badges` / `hall_of_fame` y mostrarlas en el perfil.

---

## 4. TORNEO de fin de semana — IDEA / FASE 2

Evento acotado que **concentra** a los jugadores (no fragmenta como un modo always-on).

**Concepto:**
- Solo **sábado y domingo**. Un torneo distinto **por cada uno de los 12 idiomas**.
- **50 tableros iguales para todos** (mismos tableros → ranking comparable y justo).
- **Desbloqueo progresivo:** el tablero N+1 no se activa hasta completar el N.
- **5 minutos por tablero** para encontrar el mayor número de palabras.
- Los puntos se **acumulan**; al cerrar el finde hay **ganador del torneo** (por idioma).
- **Ranking de victorias de torneo** (nº de torneos ganados) en las estadísticas, con
  **logros** para ganadores y TOP.

**Lo que hay que construir (≈ un modo entero):**
- Tabla `tournaments` (idioma, fin de semana, estado) + `tournament_boards` (los 50
  tableros generados por idioma/finde) + `tournament_progress` (jugador → tablero
  actual + puntos acumulados).
- **Anti-trampa (crítico):** es en solitario con marcador reportado por el cliente. El
  servidor debe **validar cada palabra contra el tablero + diccionario y recalcular la
  puntuación** (como ya hace el 1v1 sumando `player_words`). No fiarse del cliente.
- Generación de los 50 tableros por idioma/finde (semilla determinista) + scheduler
  (crear el viernes, cerrar el domingo, premiar/rankear).
- UI: entrada al torneo, lista de tableros con candado progresivo, timer de 5 min por
  tablero, marcador acumulado, ranking del torneo, pantalla de resultados/ganador.

**Nota de alcance:** hacerlo SOLO cuando lo demás esté estable y probado. Es grande.

---

## Notas de decisiones ya tomadas
- Ligas dentro del ranking global: **NO** (el Nivel/ELO ya da los escalones).
- Amigos: sin límite ni gate premium; ver ELO/historial de amigos = free.
- 1 vs 1 como gancho premium: free 15 partidas/día (contador visible), premium ilimitado.
