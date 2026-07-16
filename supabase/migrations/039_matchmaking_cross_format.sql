-- ============================================================================
-- 039 — Emparejar formatos distintos, preguntando antes
-- ----------------------------------------------------------------------------
-- Hasta ahora el formato (tablero + rondas) era una clave RÍGIDA: quien pedía
-- 4x4/5 rondas no veía nunca a quien esperaba en 6x6/3, aunque fueran los dos
-- únicos jugadores del idioma. Con la base instalada actual eso significa que
-- casi todo el mundo acaba contra un bot habiendo humanos esperando al lado.
--
-- Ahora, si tras unos segundos no hay nadie en TU formato, find_match propone
-- (status 'offer') a alguien que espera en OTRO formato. No empareja: devuelve
-- quién es y qué está esperando, y el cliente pregunta. Solo si el jugador
-- acepta se crea la sala, vía accept_cross_format().
--
-- QUIÉN PREGUNTA Y QUIÉN NO — la oferta solo se le hace a quien entró en la
-- cola MÁS TARDE (q.enqueued_at < mi enqueued_at). No es un detalle de UX: es
-- lo que impide el intercambio simétrico. Si los dos pudieran ofrecerse
-- mutuamente y los dos aceptaran, A se pasaría al formato de B y B al de A —
-- seguirían sin coincidir, ahora cada uno jugando lo que NO pidió. "El que
-- llega antes manda" es un orden total, así que la oferta va siempre en una
-- sola dirección y el que ya esperaba juega justo lo que pidió, sin enterarse.
-- ============================================================================

-- Cuándo empieza a proponerse formato cruzado. Tiene que caber ENTERO por
-- debajo del relevo del bot (8 s en find-match): si la oferta saliera después,
-- el jugador ya estaría jugando contra la máquina y no llegaría a verla.
CREATE OR REPLACE FUNCTION public.mm_cross_offer_after_seconds()
RETURNS INT AS $$
  SELECT 4;
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- find_match con oferta de formato cruzado.
--
-- Firma nueva (7 parámetros, +p_exclude) y RETURNS TABLE nuevo (+2 columnas):
-- las dos cosas obligan a TIRAR la anterior. Si se dejara, PostgreSQL trataría
-- las dos como sobrecargas y la Edge Function podría seguir llamando a la vieja
-- sin enterarse (mismo motivo que en 035).
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.find_match(UUID, TEXT, INT, INT, TEXT, TEXT);

CREATE OR REPLACE FUNCTION public.find_match(
  p_player       UUID,
  p_language     TEXT,
  p_board_size   INT,
  p_rounds       INT,
  p_display_name TEXT,
  p_avatar       TEXT,
  -- Rivales cuya oferta ya ha rechazado el jugador en esta búsqueda. Los manda
  -- el cliente; sin esto le repetiríamos la misma propuesta cada 1,5 s.
  p_exclude      UUID[] DEFAULT '{}'
)
RETURNS TABLE (
  status           TEXT,
  room_code        TEXT,
  is_host          BOOLEAN,
  opponent_id      UUID,
  opponent_name    TEXT,
  opponent_avatar  TEXT,
  opponent_elo     INT,
  waited_seconds   INT,
  -- Solo con status 'offer': el formato que espera el rival propuesto.
  offer_board_size INT,
  offer_rounds     INT
) AS $$
DECLARE
  v_elo       INT;
  v_rounds    INT := LEAST(GREATEST(COALESCE(p_rounds, 5), 1), 5);
  v_exclude   UUID[] := COALESCE(p_exclude, '{}');
  v_mine      public.matchmaking_queue%ROWTYPE;
  v_rival     public.matchmaking_queue%ROWTYPE;
  v_offer     public.matchmaking_queue%ROWTYPE;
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

  DELETE FROM public.matchmaking_queue
   WHERE enqueued_at < NOW() - INTERVAL '2 minutes';

  INSERT INTO public.matchmaking_queue AS q (
    player_id, language, board_size, total_rounds, elo, display_name, avatar
  )
  VALUES (p_player, p_language, p_board_size, v_rounds, v_elo, p_display_name, p_avatar)
  ON CONFLICT (player_id) DO UPDATE
     SET language     = EXCLUDED.language,
         board_size   = EXCLUDED.board_size,
         total_rounds = EXCLUDED.total_rounds,
         elo          = EXCLUDED.elo
   WHERE q.matched_room_code IS NULL;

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
      v_elo, 0, NULL::INT, NULL::INT;
    RETURN;
  END IF;

  v_waited := GREATEST(EXTRACT(EPOCH FROM (NOW() - v_mine.enqueued_at))::INT, 0);
  v_window := public.mm_elo_window(v_waited);

  -- 1) Rival EXACTO: mismo idioma, mismo tablero, mismas rondas. Siempre tiene
  --    prioridad — jugar lo que pediste sin que nadie te pregunte nada es mejor
  --    que cualquier oferta.
  SELECT * INTO v_rival
    FROM public.matchmaking_queue q
   WHERE q.player_id        <> p_player
     AND q.language          = p_language
     AND q.board_size        = p_board_size
     AND q.total_rounds      = v_rounds
     AND q.matched_room_code IS NULL
     AND ABS(q.elo - v_elo)  <= v_window
   ORDER BY ABS(q.elo - v_elo), q.enqueued_at
   LIMIT 1
     FOR UPDATE SKIP LOCKED;

  IF FOUND THEN
    v_room := public.mm_generate_room_code();

    INSERT INTO public.game_rooms (
      code, host_id, board_size, language, status, max_players, total_rounds, created_at
    ) VALUES (
      v_room, p_player::TEXT, p_board_size, p_language, 'waiting', 2, v_rounds, NOW()
    );

    INSERT INTO public.room_players (room_code, player_id, player_name, player_avatar, is_host)
    VALUES
      (v_room, p_player::TEXT,          p_display_name,       p_avatar,       TRUE),
      (v_room, v_rival.player_id::TEXT, v_rival.display_name, v_rival.avatar, FALSE);

    UPDATE public.matchmaking_queue
       SET matched_room_code = v_room,
           matched_opponent  = p_player,
           matched_is_host   = FALSE
     WHERE player_id = v_rival.player_id;

    DELETE FROM public.matchmaking_queue WHERE player_id = p_player;

    RETURN QUERY SELECT
      'matched'::TEXT, v_room, TRUE,
      v_rival.player_id, v_rival.display_name, v_rival.avatar, v_rival.elo, v_waited,
      NULL::INT, NULL::INT;
    RETURN;
  END IF;

  -- 2) Nadie en mi formato. ¿Hay alguien esperando en OTRO formato al que
  --    proponérselo? Solo a partir de mm_cross_offer_after_seconds: antes de
  --    eso todavía puede aparecer alguien que pidió exactamente lo mismo, y
  --    preguntar sin necesidad es peor que no preguntar.
  IF v_waited >= public.mm_cross_offer_after_seconds() THEN
    SELECT * INTO v_offer
      FROM public.matchmaking_queue q
     WHERE q.player_id        <> p_player
       AND q.language          = p_language
       AND q.matched_room_code IS NULL
       AND NOT (q.player_id = ANY (v_exclude))
       -- Solo se ofrece hacia ATRÁS: el que llegó antes no cambia de formato.
       AND q.enqueued_at       < v_mine.enqueued_at
       AND ABS(q.elo - v_elo)  <= v_window
     ORDER BY q.enqueued_at, ABS(q.elo - v_elo)
     LIMIT 1;

    IF FOUND THEN
      RETURN QUERY SELECT
        'offer'::TEXT, NULL::TEXT, NULL::BOOLEAN,
        v_offer.player_id, v_offer.display_name, v_offer.avatar, v_offer.elo,
        v_waited, v_offer.board_size, v_offer.total_rounds;
      RETURN;
    END IF;
  END IF;

  RETURN QUERY SELECT
    'waiting'::TEXT, NULL::TEXT, NULL::BOOLEAN,
    NULL::UUID, NULL::TEXT, NULL::TEXT, NULL::INT, v_waited,
    NULL::INT, NULL::INT;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- accept_cross_format — el jugador ha dicho que sí a la oferta.
--
-- Empareja con ESE rival concreto y en EL FORMATO DEL RIVAL. No se reencola al
-- que acepta con el nuevo formato para que find_match los junte "solos": eso
-- dependería de que su fila no envejeciera de más (el relevo del bot está a 8 s
-- y pensarse la oferta se come esos segundos) y de que nadie le robara el rival
-- entre medias. Aquí se cierra en una transacción y se acabó.
--
-- Si el rival ya no está (se fue, o lo cogió otro), devuelve 'gone' y el cliente
-- sigue buscando como si nada.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.accept_cross_format(
  p_player       UUID,
  p_rival        UUID,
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
  board_size      INT,
  total_rounds    INT
) AS $$
DECLARE
  v_rival public.matchmaking_queue%ROWTYPE;
  v_room  TEXT;
BEGIN
  -- El propio id montaría una sala de uno: la fila existe y está sin emparejar,
  -- así que todo lo de abajo la daría por buena.
  IF p_player = p_rival THEN
    RAISE EXCEPTION 'rival invalido: % es el propio jugador', p_rival;
  END IF;

  -- Bloqueo real (sin SKIP LOCKED): si otro emparejador está tocando esta fila
  -- queremos esperarle y leer el resultado, no saltarnos al rival y decirle al
  -- jugador "ya no está" cuando quizá sigue libre.
  SELECT * INTO v_rival
    FROM public.matchmaking_queue q
   WHERE q.player_id = p_rival
     FOR UPDATE;

  IF NOT FOUND OR v_rival.matched_room_code IS NOT NULL THEN
    RETURN QUERY SELECT
      'gone'::TEXT, NULL::TEXT, NULL::BOOLEAN,
      NULL::UUID, NULL::TEXT, NULL::TEXT, NULL::INT, NULL::INT, NULL::INT;
    RETURN;
  END IF;

  v_room := public.mm_generate_room_code();

  -- El formato es el DEL RIVAL: es lo que ha aceptado quien acepta.
  INSERT INTO public.game_rooms (
    code, host_id, board_size, language, status, max_players, total_rounds, created_at
  ) VALUES (
    v_room, p_player::TEXT, v_rival.board_size, v_rival.language,
    'waiting', 2, v_rival.total_rounds, NOW()
  );

  INSERT INTO public.room_players (room_code, player_id, player_name, player_avatar, is_host)
  VALUES
    (v_room, p_player::TEXT,          p_display_name,       p_avatar,       TRUE),
    (v_room, v_rival.player_id::TEXT, v_rival.display_name, v_rival.avatar, FALSE);

  UPDATE public.matchmaking_queue
     SET matched_room_code = v_room,
         matched_opponent  = p_player,
         matched_is_host   = FALSE
   WHERE player_id = v_rival.player_id;

  DELETE FROM public.matchmaking_queue WHERE player_id = p_player;

  RETURN QUERY SELECT
    'matched'::TEXT, v_room, TRUE,
    v_rival.player_id, v_rival.display_name, v_rival.avatar, v_rival.elo,
    v_rival.board_size, v_rival.total_rounds;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Permisos: igual que el resto del emparejamiento — solo la Edge Function
-- (service_role) entra. Estas funciones crean salas y mueven la cola; un
-- cliente con la anon key llamándolas a mano podría montarse partidas a medida.
-- ----------------------------------------------------------------------------
REVOKE EXECUTE ON FUNCTION public.find_match(UUID, TEXT, INT, INT, TEXT, TEXT, UUID[])
  FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.find_match(UUID, TEXT, INT, INT, TEXT, TEXT, UUID[])
  TO service_role;

REVOKE EXECUTE ON FUNCTION public.accept_cross_format(UUID, UUID, TEXT, TEXT)
  FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.accept_cross_format(UUID, UUID, TEXT, TEXT)
  TO service_role;

REVOKE EXECUTE ON FUNCTION public.mm_cross_offer_after_seconds()
  FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.mm_cross_offer_after_seconds()
  TO service_role;
