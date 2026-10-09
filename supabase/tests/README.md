# Pruebas de las migraciones

Levantan un **PostgreSQL real** (binario embebido: sin Docker, sin root, sin
tocar producción), aplican las migraciones tal cual están en el repo y ejercitan
la lógica.

```bash
cd supabase/tests
npm install
npm test
```

**En WSL** hay que sacar el directorio de datos del repo: sobre `/mnt/c` los
permisos se ven siempre 0777 e `initdb` se niega a arrancar ahí (exige
0700/0750, error *"data directory has invalid permissions"*).

```bash
PGDATA_DIR=/tmp/letrixa_pgdata PGDATA_CONC_DIR=/tmp/letrixa_pgdata_conc \
PGDATA_GHOST_DIR=/tmp/letrixa_pgdata_ghosts PGDATA_LINK_DIR=/tmp/letrixa_pgdata_link npm test
```

**Al añadir una migración del emparejador, métela en la lista de las dos
pruebas** (`MIGRATIONS` en `migrations_test.mjs`, y la lista equivalente en
`matchmaking_concurrency_test.mjs`). Cada migración REDEFINE `find_match` sobre
la anterior, así que una lista a medias no falla: certifica en silencio una
versión de la función que ya no es la que corre en producción. Pasó con la 035,
que estuvo desplegada sin una sola prueba porque la lista se quedó en la 034.

- `migrations_test.mjs` — ELO (K por nivel, suelo, techo de bot), idempotencia
  por sala y por duelo, anti-farmeo, marcador calculado en servidor desde
  `player_words`, `pick_bot`, la oferta de formato cruzado de la 039 (solo se
  ofrece al que llegó después, aceptar crea la sala con el formato del que
  esperaba, rechazar no repite), y que `anon` NO pueda ejecutar los RPC que
  mueven puntuación.
- `matchmaking_concurrency_test.mjs` — 12 jugadores llamando a `find_match` a la
  vez desde conexiones distintas. Comprueba lo único que de verdad importa del
  emparejador: que dos jugadores que se buscan **no acaben en salas distintas**.
- `challenge_season_test.mjs` — ranking del reto diario por temporada (045):
  que la puntuación **acumule y nunca baje** (el bug de la ventana de 7 días),
  que un reintento del mismo día no cuente dos veces, el tope de 135 por reto,
  el orden y la numeración por idioma, y que al cerrar temporada el TOP 3 de
  **cada idioma** reciba insignia y la temporada nueva empiece a cero sin
  borrar el histórico.
- `ghost_players_test.mjs` — jugadores de relleno (046): que el alta cree el
  número pedido por idioma con los nombres del roster de 1v1 (saltándose los
  que ya tenga un humano), que sea idempotente y ampliable, que el pase diario
  sume puntos globales y **como mucho un reto al día** por muchos pases que
  haya, que el ELO suba, baje y nunca se salga de la horquilla de su nivel
  (con la liga siguiéndolo), que la limpieza de inactivos no se los lleve y
  que `anon` no pueda ejecutar ni el alta ni el pase.
- `link_account_test.mjs` — vincular cuenta (050): que vincular NO conceda
  premium ni borre el device_id, que restaurar en un móvil nuevo re-ate el
  jugador a ese dispositivo (y el de usar y tirar suelte su device_id), que un
  premium de pago vincule desde `premium_devices`, y que nadie se quede con el
  jugador de otra cuenta.

Estas pruebas ya han cazado un bug que ni el parser de PostgreSQL ni el análisis
estático podían ver: una variable `code` dentro de `mm_generate_room_code()` era
ambigua contra la columna `game_rooms.code`, y la función reventaba en tiempo de
ejecución (error 42702) en el primer emparejamiento.

El esquema base (`public_players`, `game_rooms`, `room_players`, `player_words`,
roles `anon`/`authenticated`/`service_role`) se recrea de forma reducida dentro
de cada test: solo lo que las migraciones nuevas necesitan. Si una migración
futura toca otras tablas, hay que añadirlas ahí.
