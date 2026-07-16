-- ============================================================================
-- 033 — Multijugador en tiempo real contra desconocidos (matchmaking)
-- ----------------------------------------------------------------------------
-- El emparejador NO juega la partida: solo empareja y CREA LA SALA. A partir de
-- ahí se reutiliza tal cual la maquinaria que ya existe (game_rooms /
-- room_players / game_rounds / player_words + GameProvider). Por eso esto es
-- abordable: la partida en tiempo real ya funciona, lo único que faltaba era
-- quién juega contra quién.
--
-- FLUJO:
--   1. El cliente llama a find-match (Edge Function) cada ~1,5 s.
--   2. find_match() mete al jugador en la cola e intenta emparejarlo con el
--      rival de ELO más cercano. La ventana de ELO SE ABRE con la espera:
--      ±75 (0-3 s) → ±150 (3-6 s) → cualquiera (6-8 s).
--   3. A los 8 s sin rival humano, la Edge Function pide un BOT (pick_bot) y la
--      partida se juega en local contra BotEngine.
--
-- ATOMICIDAD: el emparejado usa FOR UPDATE SKIP LOCKED. Sin eso, dos clientes
-- que se buscan a la vez se emparejan cada uno con el otro y crean DOS salas
-- distintas (cada uno esperando en la suya). Es el fallo clásico de un
-- matchmaking hecho a mano.
-- ============================================================================

-- ── Cola de emparejamiento ─────────────────────────────────────────────────
-- Un jugador solo puede estar en una búsqueda a la vez → player_id es la PK.
CREATE TABLE IF NOT EXISTS public.matchmaking_queue (
  player_id         UUID PRIMARY KEY
                      REFERENCES public.public_players(id) ON DELETE CASCADE,
  language          TEXT NOT NULL,
  board_size        INT  NOT NULL DEFAULT 4,
  elo               INT  NOT NULL DEFAULT 1000,
  display_name      TEXT NOT NULL,
  avatar            TEXT NOT NULL DEFAULT 'Avatar_1',
  enqueued_at       TIMESTAMPTZ NOT NULL DEFAULT NOW(),

  -- Los rellena el OTRO jugador cuando es él quien nos empareja: en su llamada
  -- crea la sala y marca aquí nuestra fila. En nuestro siguiente sondeo
  -- encontramos la sala ya montada.
  matched_room_code TEXT,
  matched_opponent  UUID,
  matched_is_host   BOOLEAN
);

CREATE INDEX IF NOT EXISTS idx_mmq_search
  ON public.matchmaking_queue(language, board_size, elo)
  WHERE matched_room_code IS NULL;

ALTER TABLE public.matchmaking_queue ENABLE ROW LEVEL SECURITY;

-- ── Roster de bots ──────────────────────────────────────────────────────────
-- ~45 por idioma. NUNCA viven en public_players: si estuvieran, aparecerían en
-- los rankings públicos y contaminarían la competición real. El emparejador es
-- quien elige el bot y le asigna un ELO cercano al del jugador, así que el
-- servidor sabe contra QUÉ se jugó (y puede validar el resultado reportado).
CREATE TABLE IF NOT EXISTS public.bot_profiles (
  id           TEXT PRIMARY KEY,             -- 'bot_es_01'
  language     TEXT NOT NULL,                -- idioma "nativo" del bot
  display_name TEXT NOT NULL,                -- 'LUCIA-4T2' (mismo formato que un jugador real)
  avatar       TEXT NOT NULL,                -- 'Avatar_1'..'Avatar_10'
  level        TEXT NOT NULL
                 CHECK (level IN ('easy', 'medium', 'hard', 'expert'))
);

CREATE INDEX IF NOT EXISTS idx_bot_profiles_lang ON public.bot_profiles(language, level);

ALTER TABLE public.bot_profiles ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- Emparejamiento
-- ============================================================================

-- Ventana de ELO aceptable según los segundos que lleva esperando el jugador.
-- Se abre con el tiempo: primero busca rival parecido, luego se conforma.
CREATE OR REPLACE FUNCTION public.mm_elo_window(p_waited_seconds INT)
RETURNS INT AS $$
  SELECT CASE
    WHEN COALESCE(p_waited_seconds, 0) < 3 THEN 75
    WHEN COALESCE(p_waited_seconds, 0) < 6 THEN 150
    ELSE 100000   -- a partir de 6 s, cualquier rival humano es mejor que un bot
  END;
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- Código de sala de 6 caracteres, mismo formato que el que genera el cliente.
-- Sin vocales ni caracteres ambiguos (0/O, 1/I) para que se pueda dictar.
CREATE OR REPLACE FUNCTION public.mm_generate_room_code()
RETURNS TEXT AS $$
DECLARE
  v_chars TEXT := 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
  -- OJO con los nombres: una variable llamada `code` sería ambigua contra la
  -- columna game_rooms.code y plpgsql aborta con error 42702 en tiempo de
  -- EJECUCIÓN (no al crear la función).
  v_code  TEXT;
  i       INT;
BEGIN
  LOOP
    v_code := '';
    FOR i IN 1..6 LOOP
      v_code := v_code || substr(v_chars, 1 + floor(random() * length(v_chars))::INT, 1);
    END LOOP;
    EXIT WHEN NOT EXISTS (SELECT 1 FROM public.game_rooms g WHERE g.code = v_code);
  END LOOP;
  RETURN v_code;
END;
$$ LANGUAGE plpgsql SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Punto de entrada del emparejamiento. Idempotente por sondeo: se llama en
-- bucle cada ~1,5 s con los mismos parámetros.
--
-- Devuelve:
--   status 'matched' → sala creada (room_code, is_host) y datos del rival.
--   status 'waiting' → sigue en cola; waited_seconds dice cuánto lleva, y el
--                      llamante decide cuándo rendirse y pedir un bot.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.find_match(
  p_player       UUID,
  p_language     TEXT,
  p_board_size   INT,
  p_display_name TEXT,
  p_avatar       TEXT
)
RETURNS TABLE (
  status          TEXT,
  room_code       TEXT,
  is_host         BOOLEAN,
  opponent_id     UUID,
  opponent_name   TEXT,
  opponent_avatar TEXT,
  opponent_elo    INT,
  waited_seconds  INT
) AS $$
DECLARE
  v_elo       INT;
  v_mine      public.matchmaking_queue%ROWTYPE;
  v_rival     public.matchmaking_queue%ROWTYPE;
  v_waited    INT;
  v_window    INT;
  v_room      TEXT;
  v_opp_name  TEXT;
  v_opp_av    TEXT;
BEGIN
  SELECT elo INTO v_elo FROM public.public_players WHERE id = p_player;
  IF v_elo IS NULL THEN
    RAISE EXCEPTION 'jugador % no existe', p_player;
  END IF;

  -- Higiene: las búsquedas abandonadas (app cerrada a media búsqueda) quedarían
  -- en la cola emparejando a gente con fantasmas.
  DELETE FROM public.matchmaking_queue
   WHERE enqueued_at < NOW() - INTERVAL '2 minutes';

  -- Alta en la cola (o refresco de los datos de búsqueda si ya estaba).
  INSERT INTO public.matchmaking_queue AS q (
    player_id, language, board_size, elo, display_name, avatar
  )
  VALUES (p_player, p_language, p_board_size, v_elo, p_display_name, p_avatar)
  ON CONFLICT (player_id) DO UPDATE
     SET language   = EXCLUDED.language,
         board_size = EXCLUDED.board_size,
         elo        = EXCLUDED.elo
   WHERE q.matched_room_code IS NULL;  -- si ya nos emparejaron, no pisar el resultado

  -- BLOQUEO DE LA FILA PROPIA — imprescindible, y sutil.
  --
  -- Si cada transacción solo bloqueara la fila del RIVAL, dos jugadores que se
  -- buscan a la vez bloquearían cada uno la fila del otro: ninguno se bloquea,
  -- los dos se creen anfitriones, y acaban en DOS salas distintas esperando a
  -- alguien que nunca llega. SKIP LOCKED no lo evita, porque son filas
  -- distintas.
  --
  -- Bloqueando la propia PRIMERO, el rival que nos esté evaluando a la vez ve
  -- nuestra fila bloqueada y la salta (SKIP LOCKED): en el peor caso los dos se
  -- saltan mutuamente y esperan al siguiente sondeo (1,5 s), donde ya no
  -- coincidirán. Preferimos un sondeo de más a dos salas huérfanas.
  SELECT * INTO v_mine
    FROM public.matchmaking_queue
   WHERE player_id = p_player
     FOR UPDATE;

  -- ¿Nos ha emparejado ya el rival en SU llamada?
  IF v_mine.matched_room_code IS NOT NULL THEN
    SELECT pp.display_name, pp.elo INTO v_opp_name, v_elo
      FROM public.public_players pp WHERE pp.id = v_mine.matched_opponent;

    SELECT rp.player_avatar INTO v_opp_av
      FROM public.room_players rp
     WHERE rp.room_code = v_mine.matched_room_code
       AND rp.player_id::TEXT = v_mine.matched_opponent::TEXT;

    DELETE FROM public.matchmaking_queue WHERE player_id = p_player;

    RETURN QUERY SELECT
      'matched'::TEXT, v_mine.matched_room_code, COALESCE(v_mine.matched_is_host, FALSE),
      v_mine.matched_opponent, COALESCE(v_opp_name, '—'), COALESCE(v_opp_av, 'Avatar_1'),
      v_elo, 0;
    RETURN;
  END IF;

  v_waited := GREATEST(EXTRACT(EPOCH FROM (NOW() - v_mine.enqueued_at))::INT, 0);
  v_window := public.mm_elo_window(v_waited);

  -- Buscar rival. SKIP LOCKED: si otro emparejador ya está trabajando sobre esa
  -- fila, la saltamos en vez de bloquearnos o de robársela.
  SELECT * INTO v_rival
    FROM public.matchmaking_queue q
   WHERE q.player_id        <> p_player
     AND q.language          = p_language
     AND q.board_size        = p_board_size
     AND q.matched_room_code IS NULL
     AND ABS(q.elo - v_elo)  <= v_window
   ORDER BY ABS(q.elo - v_elo), q.enqueued_at
   LIMIT 1
     FOR UPDATE SKIP LOCKED;

  IF NOT FOUND THEN
    RETURN QUERY SELECT
      'waiting'::TEXT, NULL::TEXT, NULL::BOOLEAN,
      NULL::UUID, NULL::TEXT, NULL::TEXT, NULL::INT, v_waited;
    RETURN;
  END IF;

  -- Somos el anfitrión: creamos la sala con los dos jugadores dentro.
  v_room := public.mm_generate_room_code();

  INSERT INTO public.game_rooms (
    code, host_id, board_size, language, status, max_players, total_rounds, created_at
  ) VALUES (
    v_room, p_player::TEXT, p_board_size, p_language, 'waiting', 2, 5, NOW()
  );

  INSERT INTO public.room_players (room_code, player_id, player_name, player_avatar, is_host)
  VALUES
    (v_room, p_player::TEXT,          p_display_name,       p_avatar,       TRUE),
    (v_room, v_rival.player_id::TEXT, v_rival.display_name, v_rival.avatar, FALSE);

  -- Dejar la sala marcada en la fila del rival: su próximo sondeo la encontrará.
  UPDATE public.matchmaking_queue
     SET matched_room_code = v_room,
         matched_opponent  = p_player,
         matched_is_host   = FALSE
   WHERE player_id = v_rival.player_id;

  DELETE FROM public.matchmaking_queue WHERE player_id = p_player;

  RETURN QUERY SELECT
    'matched'::TEXT, v_room, TRUE,
    v_rival.player_id, v_rival.display_name, v_rival.avatar, v_rival.elo, v_waited;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- Salir de la cola (el jugador cancela la búsqueda o se le asigna un bot).
CREATE OR REPLACE FUNCTION public.cancel_match(p_player UUID)
RETURNS VOID AS $$
  DELETE FROM public.matchmaking_queue WHERE player_id = p_player;
$$ LANGUAGE sql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Elegir bot cuando no aparece nadie (a los 8 s).
--
-- El nivel del bot se elige por el ELO del jugador, y su ELO se sortea CERCA
-- del suyo (±40) para que el emparejamiento parezca real y el ELO en juego sea
-- coherente. De vez en cuando (~12%) se cuela un bot de OTRO idioma: en un
-- juego global es justo lo que pasaría, y da variedad al roster.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.pick_bot(p_player UUID, p_language TEXT)
RETURNS TABLE (
  bot_id       TEXT,
  display_name TEXT,
  avatar       TEXT,
  level        TEXT,
  bot_elo      INT,
  is_foreign   BOOLEAN
) AS $$
DECLARE
  v_elo     INT;
  v_level   TEXT;
  v_foreign BOOLEAN := (random() < 0.12);
  v_bot     public.bot_profiles%ROWTYPE;
BEGIN
  SELECT elo INTO v_elo FROM public.public_players WHERE id = p_player;
  v_elo := COALESCE(v_elo, 1000);

  v_level := CASE
    WHEN v_elo < 900  THEN 'easy'
    WHEN v_elo < 1150 THEN 'medium'
    WHEN v_elo < 1400 THEN 'hard'
    ELSE 'expert'
  END;

  SELECT * INTO v_bot
    FROM public.bot_profiles b
   WHERE b.level = v_level
     AND (CASE WHEN v_foreign THEN b.language <> p_language ELSE b.language = p_language END)
   ORDER BY random()
   LIMIT 1;

  -- Sin bot del idioma/nivel pedido (idioma sin roster): cualquiera del nivel.
  IF NOT FOUND THEN
    SELECT * INTO v_bot
      FROM public.bot_profiles b
     WHERE b.level = v_level
     ORDER BY random()
     LIMIT 1;
    v_foreign := TRUE;
  END IF;

  IF NOT FOUND THEN
    RAISE EXCEPTION 'no hay bots en el roster';
  END IF;

  RETURN QUERY SELECT
    v_bot.id, v_bot.display_name, v_bot.avatar, v_bot.level,
    GREATEST(v_elo + (floor(random() * 81) - 40)::INT, public.elo_floor()),
    v_foreign;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Cierra una partida en tiempo real y la registra (ELO incluido).
--
-- CLAVE: las puntuaciones NO las reporta el cliente. Las palabras encontradas
-- ya están en `player_words` (cada cliente las inserta durante la partida), así
-- que el servidor las suma él mismo con la fórmula oficial. Un cliente no puede
-- inflar su marcador de un plumazo: como mucho podría insertar palabras falsas,
-- que es un problema distinto (y acotado por los topes de la 032).
--
-- Fórmula (idéntica a ScoreService.pointsForWord):
--   3→1  4→3  5→5  6→7  7→10  ≥8→15
--
-- Idempotente por sala: los dos clientes llaman al terminar y solo el primero
-- registra. Devuelve NULL si la sala no tiene exactamente 2 jugadores
-- registrados como jugadores públicos (p. ej. una sala privada con invitados
-- sin cuenta): en ese caso no hay partida que puntuar.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.record_realtime_match(p_room_code TEXT)
RETURNS TABLE (
  match_id    UUID,
  result_a    TEXT,
  elo_a_delta INT,
  elo_b_delta INT,
  elo_a_after INT,
  elo_b_after INT,
  elo_applied BOOLEAN
) AS $$
DECLARE
  v_room    public.game_rooms%ROWTYPE;
  v_host    UUID;
  v_guest   UUID;
  v_score_a INT;
  v_score_b INT;
BEGIN
  SELECT * INTO v_room FROM public.game_rooms WHERE code = p_room_code;
  IF NOT FOUND THEN
    RETURN;  -- sala ya limpiada: nada que registrar
  END IF;

  -- Anfitrión y rival, en ese orden fijo (lado A = anfitrión), y solo si ambos
  -- son jugadores públicos reales.
  SELECT pp.id INTO v_host
    FROM public.room_players rp
    JOIN public.public_players pp ON pp.id::TEXT = rp.player_id
   WHERE rp.room_code = p_room_code AND rp.is_host
   LIMIT 1;

  SELECT pp.id INTO v_guest
    FROM public.room_players rp
    JOIN public.public_players pp ON pp.id::TEXT = rp.player_id
   WHERE rp.room_code = p_room_code AND NOT rp.is_host
   LIMIT 1;

  IF v_host IS NULL OR v_guest IS NULL OR v_host = v_guest THEN
    RETURN;
  END IF;

  -- Puntuación calculada EN SERVIDOR desde las palabras ya persistidas.
  SELECT
    COALESCE(SUM(CASE WHEN pw.player_id = v_host::TEXT
                      THEN public.word_points(pw.word) ELSE 0 END), 0)::INT,
    COALESCE(SUM(CASE WHEN pw.player_id = v_guest::TEXT
                      THEN public.word_points(pw.word) ELSE 0 END), 0)::INT
    INTO v_score_a, v_score_b
  FROM public.player_words pw
  WHERE pw.room_code = p_room_code;

  RETURN QUERY
  SELECT * FROM public.record_match(
    p_kind       => 'realtime',
    p_language   => v_room.language,
    p_player_a   => v_host,
    p_score_a    => v_score_a,
    p_score_b    => v_score_b,
    p_player_b   => v_guest,
    p_board_size => v_room.board_size,
    p_room_code  => p_room_code
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ============================================================================
-- PERMISOS — igual que en la 032: la anon key va dentro del APK, así que estos
-- RPC solo puede ejecutarlos service_role (Edge Functions). Si find_match
-- quedara expuesta, cualquiera podría crear salas a nombre de otros.
-- ============================================================================
REVOKE EXECUTE ON FUNCTION public.record_realtime_match(TEXT)
  FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.record_realtime_match(TEXT) TO service_role;

REVOKE EXECUTE ON FUNCTION public.find_match(UUID, TEXT, INT, TEXT, TEXT)
  FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.find_match(UUID, TEXT, INT, TEXT, TEXT) TO service_role;

REVOKE EXECUTE ON FUNCTION public.cancel_match(UUID) FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.cancel_match(UUID) TO service_role;

REVOKE EXECUTE ON FUNCTION public.pick_bot(UUID, TEXT) FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.pick_bot(UUID, TEXT) TO service_role;

REVOKE EXECUTE ON FUNCTION public.mm_generate_room_code() FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.mm_generate_room_code() TO service_role;
