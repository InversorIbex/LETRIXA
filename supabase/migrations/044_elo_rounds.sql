-- 044_elo_rounds.sql
-- ============================================================================
-- El ELO en juego escala con el NÚMERO DE RONDAS de la partida.
--
-- Hasta ahora una victoria movía lo mismo tanto si era a 1 ronda como a 5: el
-- resultado colapsaba a ganar/perder/empatar y el K-factor no miraba el formato.
-- Una partida a 5 rondas exige mucho más que una a 1, así que debe pesar más en
-- la Liga. Introducimos un multiplicador con SUELO SUAVE (una partida corta
-- sigue contando algo, no se vuelve intrascendente):
--
--   rondas → multiplicador:  1→0.6  2→0.7  3→0.8  4→0.9  5→1.0
--
-- IMPORTANTE: el cliente estima el ELO al instante al terminar (EloEstimator en
-- boogle-app) con ESTA MISMA fórmula. Si se cambia el multiplicador aquí, hay
-- que cambiarlo también allí o la estimación divergirá del valor real.
-- ============================================================================

-- Multiplicador por número de rondas (suelo suave 0.6 → 1.0). Fuera de rango se
-- satura a [1,5]; NULL cae a 5 (partidas sin formato explícito, p.ej. duelos).
CREATE OR REPLACE FUNCTION public.elo_rounds_multiplier(p_rounds INT)
RETURNS NUMERIC AS $$
  SELECT 0.6 + 0.1 * (LEAST(GREATEST(COALESCE(p_rounds, 5), 1), 5) - 1);
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- record_match gana el parámetro p_rounds (DEFAULT 5, así los llamadores
-- actuales —duelo, bot— no cambian de comportamiento). Cambiar la firma obliga a
-- soltar la versión de 12 argumentos y recrearla; el cuerpo es idéntico al de la
-- 032 salvo por el multiplicador aplicado a ambos deltas de ELO.
-- ----------------------------------------------------------------------------
DROP FUNCTION IF EXISTS public.record_match(
  TEXT, TEXT, UUID, INT, INT, UUID, TEXT, INT, INT, UUID, BOOLEAN, TEXT
);

CREATE FUNCTION public.record_match(
  p_kind       TEXT,
  p_language   TEXT,
  p_player_a   UUID,
  p_score_a    INT,
  p_score_b    INT,
  p_player_b   UUID    DEFAULT NULL,
  p_bot_id     TEXT    DEFAULT NULL,
  p_bot_elo    INT     DEFAULT NULL,
  p_board_size INT     DEFAULT NULL,
  p_duel_id    UUID    DEFAULT NULL,
  p_rated      BOOLEAN DEFAULT TRUE,
  p_room_code  TEXT    DEFAULT NULL,
  p_rounds     INT     DEFAULT 5
)
RETURNS TABLE (
  match_id     UUID,
  result_a     TEXT,
  elo_a_delta  INT,
  elo_b_delta  INT,
  elo_a_after  INT,
  elo_b_after  INT,
  elo_applied  BOOLEAN
) AS $$
DECLARE
  v_existing    public.matches%ROWTYPE;
  v_result_a    TEXT;
  v_score_a     INT := GREATEST(COALESCE(p_score_a, 0), 0);
  v_score_b     INT := GREATEST(COALESCE(p_score_b, 0), 0);
  v_elo_a       INT;
  v_elo_b       INT;
  v_played_a    INT;
  v_played_b    INT;
  v_eligible    BOOLEAN;
  v_delta_a     INT := 0;
  v_delta_b     INT := 0;
  v_new_a       INT;
  v_new_b       INT;
  v_s_a         NUMERIC;
  v_mult        NUMERIC := public.elo_rounds_multiplier(p_rounds);
  v_match_id    UUID;
BEGIN
  -- Idempotencia: un duelo o una sala generan como mucho UNA partida. Los dos
  -- clientes de una partida en tiempo real reportan el final; el segundo en
  -- llegar recibe el resultado ya registrado, sin volver a mover el ELO.
  IF p_duel_id IS NOT NULL OR p_room_code IS NOT NULL THEN
    SELECT * INTO v_existing
      FROM public.matches
     WHERE (p_duel_id   IS NOT NULL AND duel_id   = p_duel_id)
        OR (p_room_code IS NOT NULL AND room_code = p_room_code);
    IF FOUND THEN
      RETURN QUERY SELECT
        v_existing.id, v_existing.result_a,
        v_existing.elo_a_delta, v_existing.elo_b_delta,
        COALESCE(v_existing.elo_a_before, 1000) + v_existing.elo_a_delta,
        COALESCE(v_existing.elo_b_before, 1000) + v_existing.elo_b_delta,
        v_existing.elo_applied;
      RETURN;
    END IF;
  END IF;

  -- Resultado desde las puntuaciones.
  IF v_score_a > v_score_b THEN
    v_result_a := 'win';
  ELSIF v_score_a < v_score_b THEN
    v_result_a := 'lose';
  ELSE
    v_result_a := 'draw';
  END IF;

  -- Bloqueo de las filas implicadas para que dos partidas simultáneas del mismo
  -- jugador no pisen su ELO (lectura-modificación-escritura).
  -- SIEMPRE en orden de id: si dos partidas comparten jugadores y cada una los
  -- bloqueara en su propio orden, se producirían deadlocks.
  PERFORM 1
     FROM public.public_players
    WHERE id IN (p_player_a, p_player_b)
    ORDER BY id
      FOR UPDATE;

  SELECT elo, elo_matches INTO v_elo_a, v_played_a
    FROM public.public_players WHERE id = p_player_a;
  IF v_elo_a IS NULL THEN
    RAISE EXCEPTION 'player_a % no existe', p_player_a;
  END IF;

  IF p_player_b IS NOT NULL THEN
    SELECT elo, elo_matches INTO v_elo_b, v_played_b
      FROM public.public_players WHERE id = p_player_b;
    IF v_elo_b IS NULL THEN
      RAISE EXCEPTION 'player_b % no existe', p_player_b;
    END IF;
  ELSE
    -- Bot: su ELO lo asigna el emparejador (cercano al del jugador).
    v_elo_b := GREATEST(COALESCE(p_bot_elo, v_elo_a), public.elo_floor());
    v_played_b := 0;
  END IF;

  v_eligible := COALESCE(p_rated, TRUE)
                AND public.elo_is_eligible(p_player_a, p_player_b);

  -- Por encima del techo del bot, jugar contra bots es amistoso: no mueve ELO.
  IF p_kind = 'bot' AND v_elo_a >= public.elo_bot_ceiling() THEN
    v_eligible := FALSE;
  END IF;

  IF v_eligible THEN
    v_s_a := CASE v_result_a WHEN 'win' THEN 1.0 WHEN 'draw' THEN 0.5 ELSE 0.0 END;

    -- El multiplicador por rondas (v_mult) escala el K-factor: más rondas, más
    -- ELO en juego.
    v_delta_a := ROUND(
      public.elo_k_factor(v_played_a, p_kind) * v_mult *
      (v_s_a - public.elo_expected(v_elo_a, v_elo_b))
    );
    v_new_a := GREATEST(v_elo_a + v_delta_a, public.elo_floor());
    IF p_kind = 'bot' THEN
      v_new_a := LEAST(v_new_a, public.elo_bot_ceiling());
    END IF;
    v_delta_a := v_new_a - v_elo_a;  -- delta REAL tras suelo/techo

    UPDATE public.public_players
       SET elo         = v_new_a,
           elo_matches = elo_matches + 1,
           elo_peak    = GREATEST(elo_peak, v_new_a)
     WHERE id = p_player_a;

    IF p_player_b IS NOT NULL THEN
      v_delta_b := ROUND(
        public.elo_k_factor(v_played_b, p_kind) * v_mult *
        ((1.0 - v_s_a) - public.elo_expected(v_elo_b, v_elo_a))
      );
      v_new_b := GREATEST(v_elo_b + v_delta_b, public.elo_floor());
      v_delta_b := v_new_b - v_elo_b;

      UPDATE public.public_players
         SET elo         = v_new_b,
             elo_matches = elo_matches + 1,
             elo_peak    = GREATEST(elo_peak, v_new_b)
       WHERE id = p_player_b;
    ELSE
      v_new_b := v_elo_b;  -- el bot no persiste ELO
    END IF;
  ELSE
    v_new_a := v_elo_a;
    v_new_b := v_elo_b;
  END IF;

  INSERT INTO public.matches (
    kind, language, board_size, duel_id, room_code,
    player_a, player_b, bot_id,
    score_a, score_b, result_a,
    elo_a_before, elo_b_before, elo_a_delta, elo_b_delta, elo_applied
  ) VALUES (
    p_kind, p_language, p_board_size, p_duel_id, p_room_code,
    p_player_a, p_player_b, p_bot_id,
    v_score_a, v_score_b, v_result_a,
    v_elo_a, v_elo_b, v_delta_a, v_delta_b, v_eligible
  )
  RETURNING id INTO v_match_id;

  RETURN QUERY SELECT
    v_match_id, v_result_a, v_delta_a, v_delta_b, v_new_a, v_new_b, v_eligible;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- Permisos: al recrear la función con firma nueva se pierden los GRANT. Se
-- vuelven a cerrar (solo Edge Functions) EXACTAMENTE como en la 032 — sin esto
-- cualquiera con la anon key podría llamar a record_match y regalarse ELO.
REVOKE EXECUTE ON FUNCTION public.record_match(
  TEXT, TEXT, UUID, INT, INT, UUID, TEXT, INT, INT, UUID, BOOLEAN, TEXT, INT
) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.record_match(
  TEXT, TEXT, UUID, INT, INT, UUID, TEXT, INT, INT, UUID, BOOLEAN, TEXT, INT
) TO service_role;

-- ----------------------------------------------------------------------------
-- La partida en tiempo real ya conoce sus rondas: la sala guarda total_rounds
-- (migración 035). Se las pasa a record_match. Idéntica a la 033 salvo el nuevo
-- argumento; CREATE OR REPLACE conserva sus GRANT (la firma no cambia).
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
    p_room_code  => p_room_code,
    p_rounds     => v_room.total_rounds
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;
