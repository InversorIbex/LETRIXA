# DESARROLLO — Estado y pendientes

Última actualización: **2026-07-13**
Rama de trabajo: `fix/security-critical`

Este fichero es el punto de retomada: qué está hecho pero **sin desplegar**, qué
falta, y en qué orden conviene hacerlo.

---

## ⚠️ Lo primero al retomar

**Hay trabajo terminado en local que NO está desplegado.** Ni la base de datos ni
las Edge Functions de producción saben nada de las migraciones 032/033/034 ni de
las funciones nuevas. La app tampoco está publicada con estos cambios.

**Nada de esto debería entrar en la misma release que el lanzamiento en Play
Store.** El lanzamiento conviene hacerlo con lo que ya está rodado.

---

## 1. Fix del reto diario — HECHO, pendiente de publicar

Bug: quien jugaba entre las 00:00 y la 01:00 dejaba la pantalla del reto diario
en **carga infinita** al día siguiente (bucle de reinicialización).

Causa: `getChallengeNumber()` contaba *instantes reales* transcurridos desde el
epoch, mientras las claves de SharedPreferences usan la *fecha de calendario*.
Desde el cambio de hora de marzo faltaba 1 hora, así que entre las 00:00 y la
01:00 el número de reto era el de ayer aunque la fecha ya fuera la de hoy. El
resultado guardado con el número desfasado hacía que el detector de cambio de día
del `build()` reinicializara en bucle.

Hecho:
- `getChallengeNumber()` compara **fechas de calendario en UTC** → avanza exacto
  a las 00:00 locales, inmune al cambio de hora.
- Eliminada la línea que sobrescribía `_challengeNumber` con el número guardado
  (era la que cerraba el bucle). **Los dispositivos ya atascados se curan solos
  al actualizar**, sin borrar datos.
- **Renumerado el contador: el 13-jul-2026 es el reto #1** (antes iba por el
  #194, feo para un lanzamiento). Constante `_challengeEpoch` en
  `daily_challenge_service.dart`.

Efectos secundarios asumidos: la secuencia de palabras vuelve al principio (algún
tester puede reencontrar una palabra), y el diálogo de "ya completado" puede
reaparecer una vez en dispositivos existentes.

**Pendiente:** publicar la app con este fix. Es lo único de la lista que sí
debería ir en la release del lanzamiento.

---

## 2. ELO + registro de partidas (fase 1) — HECHO, SIN DESPLEGAR

`supabase/migrations/032_matches_and_elo.sql`

Hallazgo de fondo: las partidas en tiempo real **no dejaban ningún registro en
servidor** (`game_rooms`/`player_words` se borran; `game_results` existe pero la
app nunca escribió en ella). Sin registro no hay ELO, ni head-to-head, ni
historial. La tabla `matches` es ese registro y el cimiento de todo lo social.

Hecho:
- Tabla `matches` (`realtime` | `duel` | `bot`), idempotente por `duel_id` y por
  `room_code`.
- `elo` / `elo_matches` / `elo_peak` en `public_players`. Todos parten de 1000.
- `record_match()`: RPC atómico que registra y aplica ELO a ambos jugadores.
  K=32 normal, 40 en las 10 primeras partidas, **16 contra bot**. Suelo 100.
- **Techo de bot 1500 (`elo_bot_ceiling`)**: sin él, ganar siempre a un bot (que
  se empareja a tu mismo ELO) da +8 indefinidamente y un cliente parcheado llega
  a Maestro en 4 días. Con techo, los bots te llevan como mucho a Oro.
- Anti-farmeo: solo 3 partidas/día con ELO contra el **mismo** rival + tope de 30
  partidas puntuables al día.
- `submit-duel-score` ahora registra la partida, aplica ELO y **exige `deviceId`**
  (no pedía ninguna prueba de posesión: agujero abierto hoy).
- Cerrado el mismo agujero en `apply_competitive_delta`, `apply_duel_result` e
  `increment_duels_created`: estaban expuestos vía PostgREST y **cualquiera con
  la anon key (que viaja dentro del APK) podía inflarse el `season_score`**.

Compatibilidad: los clientes ya publicados no envían `deviceId`; su duelo se
resuelve igual pero **no mueve la Liga** (`p_rated=false`). Cuando el parque esté
actualizado se puede exigir siempre.

---

## 3. Multijugador contra desconocidos (fase 4) — HECHO, SIN DESPLEGAR

`033_matchmaking.sql` + `034_bot_roster.sql` + 3 Edge Functions + cliente.

- Hub de multijugador reestructurado a **3 tarjetas**: contra otros jugadores /
  en tiempo real con amigos (código-QR) / duelo.
- `find_match()` mete en cola y **crea la sala**; a partir de ahí se reutiliza
  toda la maquinaria existente (`GameProvider.attachToMatchedRoom`).
- Ventana de ELO que se abre con la espera: ±75 (0-3 s) → ±150 (3-6 s) →
  cualquiera. **Bot a los 8 s.**
- Roster de **540 bots** (45 × 12 idiomas) en `bot_profiles`, con nombre con
  formato de jugador (`LUCIA-TZ4`) y avatares de jugador. **Nunca** en
  `public_players`: contaminarían los rankings. ~12% de las veces, bot de otro
  idioma. Generados con `scripts/gen_bots.mjs`.
- En tiempo real **el servidor calcula el marcador** sumando `player_words`
  (`word_points`, misma fórmula que `ScoreService`): no se fía del cliente.
  Contra bot el marcador sí llega del cliente (partida local) → por eso K=16 y
  techo.
- El emparejamiento **consume cupo diario** de partidas free (10/día): la sala la
  crea el servidor, así que si no se saltaría el límite de `GameLimitService`.
  *(Decisión revisable: quizá las partidas emparejadas no deban gastar cupo.)*

---

## 4. Verificación hecha

`supabase/tests/` (`npm install && npm test`) levanta un **PostgreSQL real
embebido** (sin Docker ni root), aplica las migraciones y ejercita la lógica:

- `migrations_test.mjs` — 25/25 en verde: ELO, suelo, techo de bot, anti-farmeo,
  idempotencia, marcador en servidor, `pick_bot`, y que `anon` NO pueda ejecutar
  los RPC de puntuación.
- `matchmaking_concurrency_test.mjs` — 12 jugadores buscando **a la vez** desde
  conexiones distintas → 6 salas, 2 jugadores y 1 anfitrión cada una, cero salas
  huérfanas.

Dos bugs reales cazados aquí (ni el parser ni `flutter analyze` los veían):
1. Variable `code` ambigua contra la columna `game_rooms.code` en
   `mm_generate_room_code()` → **error 42702 en ejecución**, habría petado en el
   primer emparejamiento en producción.
2. Concurrencia: si cada transacción bloquea solo la fila del rival, dos
   jugadores que se buscan a la vez **no se serializan y ambos crean sala**. Se
   arregla bloqueando primero la fila propia.

**Usar este banco de pruebas para toda migración con plpgsql.**

---

## 5. PENDIENTE — por orden recomendado

### 5.1. Desplegar lo que ya está hecho

En este orden (o las funciones llamarán a RPC que aún no existen):

```bash
supabase db push
supabase functions deploy find-match
supabase functions deploy cancel-match
supabase functions deploy report-match
supabase functions deploy submit-duel-score
```

Antes de `db push`, conviene probar contra una BD de pruebas: las migraciones
están validadas contra un Postgres real local, pero **nunca se han ejecutado
contra el esquema completo de producción**.

### 5.2. Dificultad adaptativa del bot (pequeño, solo cliente)

Hoy el bot elige nivel **por tu ELO** (easy/medium/hard/expert), pero **no está
hecho el "déjale ganar a veces"**: si el jugador lleva 2 derrotas seguidas, el bot
debería ir un 10-15% más lento y bajar su `maxWordLength`; si lleva racha o está
en liga alta, más agresivo. Se hace con `SharedPreferences` (forma reciente), sin
tocar servidor. `BotEngine` ya expone los tres mandos: `wordsPerMinute`,
`maxWordLength`, `coverage`.

Cuidado: que no se note. Un bot que se queda a 1 punto sistemáticamente se
detecta y sienta peor que perder.

### 5.3. Liga por ELO (fase 3)

Hoy el ELO **se calcula y se guarda, pero las divisiones siguen derivando de
`season_score`** (migraciones 012/013/024/025). Falta:

- `current_league` derivada del ELO. Umbrales propuestos (reutilizando los 6 IDs
  de liga que ya existen, con sus insignias):

  | Liga | ELO |
  |---|---|
  | Arcilla | < 900 |
  | Bronce | 900–1099 |
  | Plata | 1100–1299 |
  | Oro | 1300–1499 |
  | Zafiro | 1500–1749 |
  | Maestro | ≥ 1750 |

- Reset suave al cerrar temporada: `elo = 1000 + (elo − 1000) × 0.5`, en lugar del
  descenso por inactividad actual.
- Decidir qué hace `season_score`: propuesta → deja de gobernar la liga y se
  queda como "ranking de puntos de la temporada".
- Tocar `close_season()`, `get_league_for_score()` y el trigger
  `player_league_sync`.
- UI: mostrar ELO y división en perfil y ranking.

### 5.4. Amigos (fase 2)

- **El código de amigo ya existe**: `public_players.display_name` es único
  (`MANU-3K7`). Complementos gratis: QR (`qr_flutter` + `mobile_scanner`, ya en el
  proyecto) y deep link (`deep_link_service`, ya funciona).
- Tabla `friendships(requester_id, addressee_id, status, ...)` con
  `pending | accepted | blocked`. Bloquear desde el día 1: sin él, el spam de
  invitaciones no tiene respuesta.
- 4 Edge Functions: `send-friend-request`, `respond-friend-request`,
  `remove-friend`, `list-friends`. Rate limit en la primera (patrón de la 029).
- **Retar a un amigo (asíncrono) es casi gratis**: el modo Duelo ya soporta
  participantes `invited`; solo falta que `create-duel` acepte destinatarios en
  vez de generar un enlace.
- **Retar a un amigo en tiempo real** es más caro: necesita presencia
  (`last_seen_at` refrescado cada 30 s basta) + invitación con caducidad ~60 s.
- Stats con amigos: ranking de amigos (un tipo `'friends'` más en `get_rankings`)
  y head-to-head, ambos ya posibles gracias a `matches`.

⚠️ **La identidad free se ancla al Android ID**: cambiar de móvil = perder la
cuenta y con ella todos los amigos. Los amigos son el mejor argumento para
empujar el vínculo de cuenta Google/email (que ya existe para premium).

### 5.5. Notificaciones push (FCM)

Hoy **no hay push**, solo notificaciones locales
(`flutter_local_notifications`). Sin FCM, una petición de amistad o un reto solo
se ven al abrir la app. Firebase ya está integrado (Analytics + Crashlytics,
proyecto `letrixa-701f7`), así que FCM es viable pero es trabajo real: token por
dispositivo, permiso Android 13+, y una Edge Function que envíe.

---

## 6. Riesgos abiertos

- **El resultado lo reporta el cliente** (parcialmente): en tiempo real ya no (el
  servidor suma `player_words`), pero contra bot sí. Mitigado con K=16, techo de
  Oro, topes diarios y `device_id`. Pendiente de valorar: cruzar las dos versiones
  del resultado en tiempo real y no puntuar si no coinciden.
- **Palabras falsas**: un cliente parcheado podría insertar palabras inválidas en
  `player_words`. El servidor valida la *puntuación por longitud*, no que la
  palabra exista ni esté en el tablero.
- **Con poca base de usuarios, casi todas las partidas serán contra bot.** Los 8
  segundos no son la excepción, son el camino normal. De ahí que el bot tenga que
  ser bueno como experiencia (5.2) y que las divisiones altas exijan humanos.
