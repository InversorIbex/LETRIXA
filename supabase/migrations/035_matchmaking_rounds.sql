-- ============================================================================
-- 035 — Número de rondas elegible en el emparejamiento
-- ----------------------------------------------------------------------------
-- Antes, el jugador solo elegía el tamaño de tablero y la sala salía siempre a
-- 5 rondas (constante en find_match). Ahora elige también las rondas (1..5), y
-- eso obliga a meterlas en la CLAVE de emparejamiento: dos personas que piden
-- partidas distintas (3 rondas vs 5) no pueden acabar en la misma sala, porque
-- la sala tiene un único `total_rounds` y uno de los dos jugaría una partida
-- que no pidió.
--
-- El tiempo por ronda NO se elige: sale del tamaño del tablero
-- (GameConfig.boardSizes en el cliente) y es el mismo para los dos.
-- ============================================================================

ALTER TABLE public.matchmaking_queue
  ADD COLUMN IF NOT EXISTS total_rounds INT NOT NULL DEFAULT 5;

ALTER TABLE public.matchmaking_queue
  DROP CONSTRAINT IF EXISTS matchmaking_queue_total_rounds_check;
ALTER TABLE public.matchmaking_queue
  ADD CONSTRAINT matchmaking_queue_total_rounds_check
  CHECK (total_rounds BETWEEN 1 AND 5);

-- El índice de búsqueda tiene que cubrir la clave completa: idioma + tablero +
-- rondas (+ elo para la ventana).
DROP INDEX IF EXISTS idx_mmq_search;
CREATE INDEX IF NOT EXISTS idx_mmq_search
  ON public.matchmaking_queue(language, board_size, total_rounds, elo)
  WHERE matched_room_code IS NULL;

-- ----------------------------------------------------------------------------
-- find_match con rondas. Firma nueva (7 parámetros): hay que TIRAR la antigua,
-- porque PostgreSQL las trataría como dos sobrecargas y la Edge Function podría
-- seguir llamando a la vieja sin enterarse.
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.find_match(UUID, TEXT, INT, TEXT, TEXT);

CREATE OR REPLACE FUNCTION public.find_match(
  p_player       UUID,
  p_language     TEXT,
  p_board_size   INT,
  p_rounds       INT,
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
  v_rounds    INT := LEAST(GREATEST(COALESCE(p_rounds, 5), 1), 5);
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

  INSERT INTO public.matchmaking_queue AS q (
    player_id, language, board_size, total_rounds, elo, display_name, avatar
  )
  VALUES (p_player, p_language, p_board_size, v_rounds, v_elo, p_display_name, p_avatar)
  ON CONFLICT (player_id) DO UPDATE
     SET language     = EXCLUDED.language,
         board_size   = EXCLUDED.board_size,
         total_rounds = EXCLUDED.total_rounds,
         elo          = EXCLUDED.elo
   WHERE q.matched_room_code IS NULL;  -- si ya nos emparejaron, no pisar el resultado

  -- BLOQUEO DE LA FILA PROPIA — imprescindible (ver 033): si cada transacción
  -- bloqueara solo la del RIVAL, dos jugadores que se buscan a la vez se
  -- creerían ambos anfitriones y acabarían en DOS salas distintas.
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

  -- Rival: mismo idioma, mismo tablero, MISMAS RONDAS y ELO dentro de la
  -- ventana. La ventana de ELO se ensancha con la espera (mm_elo_window), pero
  -- el formato de partida nunca se relaja: es lo que el jugador pidió.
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
    v_room, p_player::TEXT, p_board_size, p_language, 'waiting', 2, v_rounds, NOW()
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

REVOKE EXECUTE ON FUNCTION public.find_match(UUID, TEXT, INT, INT, TEXT, TEXT)
  FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.find_match(UUID, TEXT, INT, INT, TEXT, TEXT)
  TO service_role;
