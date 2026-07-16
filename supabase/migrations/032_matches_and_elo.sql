-- ============================================================================
-- 032 — Registro de partidas (`matches`) + puntuación ELO
-- ----------------------------------------------------------------------------
-- Hasta ahora NINGUNA partida cabeza-a-cabeza dejaba registro en servidor:
--   • Tiempo real → game_rooms/player_words, que se borran al terminar.
--   • Duelo       → duel_participants, que sirve para resolver ESE duelo.
-- Sin un registro persistente no hay ELO, ni head-to-head con amigos, ni
-- historial. `matches` es ese registro y el cimiento de la Liga por ELO.
--
-- MODELO (decisión 2026-07-13):
--   • Ranking global  → global_score (como hasta ahora, solo crece).
--   • Reto diario     → daily_scores (como hasta ahora).
--   • LIGA            → ELO. Todos parten de 1000; sube al ganar y baja al
--                       perder, en tiempo real y en duelos.
--   La división por ELO y el reset por temporada llegan en una migración
--   posterior: aquí solo se introduce y se alimenta la columna `elo`, sin
--   tocar todavía current_league (que sigue derivando de season_score).
--
-- Todo el acceso va por Edge Functions con service_role (RLS sin políticas de
-- cliente), mismo patrón que duels/duel_participants en la migración 020.
-- ============================================================================

-- ── ELO en el jugador ───────────────────────────────────────────────────────
ALTER TABLE public.public_players
  ADD COLUMN IF NOT EXISTS elo         INT NOT NULL DEFAULT 1000,
  ADD COLUMN IF NOT EXISTS elo_matches INT NOT NULL DEFAULT 0,  -- partidas con ELO aplicado
  ADD COLUMN IF NOT EXISTS elo_peak    INT NOT NULL DEFAULT 1000;

CREATE INDEX IF NOT EXISTS idx_pp_language_elo
  ON public.public_players(language, elo DESC);

-- ── Registro de partidas ────────────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS public.matches (
  id            UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  created_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  kind          TEXT NOT NULL CHECK (kind IN ('realtime', 'duel', 'bot')),
  language      TEXT NOT NULL,
  board_size    INT,

  -- Duelo del que proviene (si kind='duel'). Da idempotencia: un duelo genera
  -- como mucho UNA partida, aunque submit-duel-score se reintente.
  duel_id       UUID REFERENCES public.duels(id) ON DELETE SET NULL,
  -- Sala de la que proviene (si kind='realtime'). Misma idea: los DOS clientes
  -- reportan el final de la partida, y solo el primero la registra.
  -- Sin FK: las salas se borran al terminar (room_cleanup) y la partida debe
  -- sobrevivir a su sala.
  room_code     TEXT,

  player_a      UUID NOT NULL REFERENCES public.public_players(id) ON DELETE CASCADE,
  -- NULL cuando el rival es un bot: los bots NUNCA viven en public_players,
  -- para que no contaminen los rankings públicos.
  player_b      UUID REFERENCES public.public_players(id) ON DELETE CASCADE,
  bot_id        TEXT,

  score_a       INT NOT NULL DEFAULT 0,
  score_b       INT NOT NULL DEFAULT 0,
  result_a      TEXT NOT NULL CHECK (result_a IN ('win', 'lose', 'draw')),

  elo_a_before  INT,
  elo_b_before  INT,   -- ELO asignado al bot cuando kind='bot'
  elo_a_delta   INT NOT NULL DEFAULT 0,
  elo_b_delta   INT NOT NULL DEFAULT 0,
  -- false cuando la partida no puntuó (tope diario o farmeo del mismo rival).
  elo_applied   BOOLEAN NOT NULL DEFAULT FALSE,

  CONSTRAINT matches_opponent_shape CHECK (
    (kind = 'bot'  AND player_b IS NULL     AND bot_id IS NOT NULL) OR
    (kind <> 'bot' AND player_b IS NOT NULL AND player_a <> player_b)
  )
);

CREATE INDEX IF NOT EXISTS idx_matches_player_a ON public.matches(player_a, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_matches_player_b ON public.matches(player_b, created_at DESC);
-- Un duelo = una partida (idempotencia de submit-duel-score).
CREATE UNIQUE INDEX IF NOT EXISTS idx_matches_duel_unique
  ON public.matches(duel_id) WHERE duel_id IS NOT NULL;
-- Una sala = una partida (los dos clientes reportan el final; gana el primero).
CREATE UNIQUE INDEX IF NOT EXISTS idx_matches_room_unique
  ON public.matches(room_code) WHERE room_code IS NOT NULL;

ALTER TABLE public.matches ENABLE ROW LEVEL SECURITY;

-- ============================================================================
-- Puntuación de una palabra — MISMA fórmula que ScoreService.pointsForWord en
-- la app. Vive aquí para que el servidor pueda calcular el marcador de una
-- partida en tiempo real por su cuenta (sumando `player_words`) en vez de
-- fiarse del marcador que reporte el cliente. Si se cambia la fórmula en la
-- app, hay que cambiarla aquí.
-- ============================================================================
CREATE OR REPLACE FUNCTION public.word_points(p_word TEXT)
RETURNS INT AS $$
  SELECT CASE length(COALESCE(p_word, ''))
    WHEN 3 THEN 1
    WHEN 4 THEN 3
    WHEN 5 THEN 5
    WHEN 6 THEN 7
    WHEN 7 THEN 10
    ELSE CASE WHEN length(COALESCE(p_word, '')) >= 8 THEN 15 ELSE 0 END
  END;
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ============================================================================
-- ELO
-- ============================================================================

-- Probabilidad esperada de que `p_elo` gane a `p_opp` (fórmula estándar).
CREATE OR REPLACE FUNCTION public.elo_expected(p_elo INT, p_opp INT)
RETURNS NUMERIC AS $$
  SELECT 1.0 / (1.0 + POWER(10.0, (p_opp - p_elo) / 400.0));
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- Factor K: los novatos se mueven rápido hasta encontrar su nivel; las
-- partidas contra bot pesan la MITAD, porque su resultado no es verificable en
-- servidor y no deben poder farmearse hasta Maestro.
CREATE OR REPLACE FUNCTION public.elo_k_factor(p_played INT, p_kind TEXT)
RETURNS INT AS $$
  SELECT CASE
    WHEN p_kind = 'bot' THEN 16
    WHEN COALESCE(p_played, 0) < 10 THEN 40   -- calibración inicial
    ELSE 32
  END;
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ELO mínimo: por debajo de esto no se cae, para no castigar rachas malas.
CREATE OR REPLACE FUNCTION public.elo_floor()
RETURNS INT AS $$ SELECT 100; $$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- TECHO DEL BOT: las partidas contra bot no suben el ELO por encima de esto.
--
-- Al bot se le asigna un ELO cercano al del jugador, así que ganarle siempre da
-- puntos indefinidamente: sin techo, un cliente parcheado que reporte victorias
-- llega a la división más alta en pocos días SIN jugar contra nadie, y el
-- resultado de una partida contra bot es justo el que el servidor no puede
-- verificar. Con techo, los bots te llevan como mucho a Oro y las divisiones
-- altas hay que ganárselas contra personas.
-- Por encima del techo, las partidas contra bot no mueven el ELO (ni suben ni
-- bajan): son amistosas.
CREATE OR REPLACE FUNCTION public.elo_bot_ceiling()
RETURNS INT AS $$ SELECT 1500; $$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- ¿Puntúa esta partida para el ELO?
--
-- Dos frenos anti-abuso, ambos imprescindibles:
--   1. Farmeo entre conocidos: solo las 3 primeras partidas del día contra el
--      MISMO rival dan ELO. Dos amigos no pueden regalarse la Liga.
--   2. Tope diario de 30 partidas con ELO por jugador, que acota el daño de un
--      cliente parcheado (el resultado lo reporta el cliente).
-- La partida se registra igual en `matches`; solo se guarda con delta 0.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.elo_is_eligible(
  p_player_a UUID,
  p_player_b UUID
)
RETURNS BOOLEAN AS $$
DECLARE
  v_today_count INT;
  v_pair_count  INT;
BEGIN
  SELECT COUNT(*) INTO v_today_count
    FROM public.matches
   WHERE elo_applied
     AND created_at >= date_trunc('day', NOW())
     AND (player_a = p_player_a OR player_b = p_player_a);

  IF v_today_count >= 30 THEN
    RETURN FALSE;
  END IF;

  IF p_player_b IS NOT NULL THEN
    SELECT COUNT(*) INTO v_pair_count
      FROM public.matches
     WHERE elo_applied
       AND created_at >= date_trunc('day', NOW())
       AND ((player_a = p_player_a AND player_b = p_player_b)
         OR (player_a = p_player_b AND player_b = p_player_a));

    IF v_pair_count >= 3 THEN
      RETURN FALSE;
    END IF;
  END IF;

  RETURN TRUE;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Registra una partida y aplica el ELO a ambos jugadores de forma ATÓMICA.
--
-- Es el único punto de entrada: quien resuelve una partida (submit-duel-score
-- hoy; el multijugador en tiempo real mañana) llama aquí una sola vez.
--
-- Idempotente para duelos: si ya hay una partida con ese duel_id, devuelve la
-- existente sin volver a tocar el ELO (submit-duel-score puede reintentarse).
--
-- Rival bot: p_player_b NULL + p_bot_id + p_bot_elo. Solo se actualiza el
-- jugador humano; el bot no existe en public_players.
--
-- p_rated=false registra la partida SIN tocar el ELO. Lo usa quien llama cuando
-- no puede probar que el remitente es dueño de la cuenta (clientes antiguos que
-- todavía no envían device_id): la partida cuenta para el historial, pero no
-- para la Liga.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION public.record_match(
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
  p_room_code  TEXT    DEFAULT NULL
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

    v_delta_a := ROUND(
      public.elo_k_factor(v_played_a, p_kind) *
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
        public.elo_k_factor(v_played_b, p_kind) *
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

-- ============================================================================
-- PERMISOS
-- ----------------------------------------------------------------------------
-- CRÍTICO: por defecto Postgres concede EXECUTE a PUBLIC, y PostgREST expone
-- toda función pública como RPC. La anon key viaja DENTRO del APK, así que sin
-- estos REVOKE cualquiera podría llamar a record_match y regalarse el ELO que
-- quisiera. Solo service_role (Edge Functions). Mismo patrón que 030/031.
-- ============================================================================
REVOKE EXECUTE ON FUNCTION public.record_match(
  TEXT, TEXT, UUID, INT, INT, UUID, TEXT, INT, INT, UUID, BOOLEAN, TEXT
) FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.record_match(
  TEXT, TEXT, UUID, INT, INT, UUID, TEXT, INT, INT, UUID, BOOLEAN, TEXT
) TO service_role;

REVOKE EXECUTE ON FUNCTION public.elo_is_eligible(UUID, UUID)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.elo_is_eligible(UUID, UUID) TO service_role;

-- Los RPC de puntuación que ya existían tenían el mismo agujero abierto:
-- cualquiera con la anon key podía inflar su season_score o sus victorias de
-- duelo llamándolos directamente. Se cierran aquí (solo Edge Functions).
REVOKE EXECUTE ON FUNCTION public.apply_competitive_delta(UUID, BIGINT)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.apply_competitive_delta(UUID, BIGINT) TO service_role;

REVOKE EXECUTE ON FUNCTION public.apply_duel_result(UUID, TEXT)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.apply_duel_result(UUID, TEXT) TO service_role;

REVOKE EXECUTE ON FUNCTION public.increment_duels_created(UUID)
  FROM PUBLIC, anon, authenticated;
GRANT EXECUTE ON FUNCTION public.increment_duels_created(UUID) TO service_role;

-- El ELO es público (es la Liga): el cliente debe poder leerlo, como ya lee
-- season_score. La 029 revocó el SELECT de tabla y concedió columna a columna,
-- así que las columnas nuevas hay que concederlas explícitamente.
GRANT SELECT (elo, elo_matches, elo_peak) ON public.public_players TO anon;
GRANT SELECT (elo, elo_matches, elo_peak) ON public.public_players TO authenticated;
