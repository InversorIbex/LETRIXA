-- ============================================================================
-- 016 — Ligas personalizadas (custom_leagues)
-- Permite a usuarios PREMIUM crear ligas privadas por invitación.
-- Los miembros (premium o free) se unen con un código de 6 caracteres.
-- Al finalizar la liga, el ganador se archiva con un badge.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Tabla custom_leagues
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS custom_leagues (
  code         TEXT        PRIMARY KEY,                      -- "AB12CD"
  creator_id   UUID        NOT NULL REFERENCES public_players(id) ON DELETE CASCADE,
  name         TEXT        NOT NULL CHECK (length(name) BETWEEN 3 AND 40),
  language     TEXT        NOT NULL,
  starts_at    DATE        NOT NULL DEFAULT CURRENT_DATE,
  ends_at      DATE        NOT NULL,
  max_players  INT         NOT NULL DEFAULT 20 CHECK (max_players BETWEEN 2 AND 50),
  is_finished  BOOLEAN     NOT NULL DEFAULT FALSE,
  created_at   TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CHECK (ends_at > starts_at)
);

CREATE INDEX IF NOT EXISTS idx_cl_creator     ON custom_leagues(creator_id);
CREATE INDEX IF NOT EXISTS idx_cl_active      ON custom_leagues(ends_at) WHERE NOT is_finished;
CREATE INDEX IF NOT EXISTS idx_cl_lang_active ON custom_leagues(language, is_finished);

-- ----------------------------------------------------------------------------
-- Tabla custom_league_members
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS custom_league_members (
  league_code  TEXT        NOT NULL REFERENCES custom_leagues(code) ON DELETE CASCADE,
  player_id    UUID        NOT NULL REFERENCES public_players(id)   ON DELETE CASCADE,
  league_score BIGINT      NOT NULL DEFAULT 0,
  joined_at    TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  PRIMARY KEY (league_code, player_id)
);

CREATE INDEX IF NOT EXISTS idx_clm_player
  ON custom_league_members(player_id);
CREATE INDEX IF NOT EXISTS idx_clm_score
  ON custom_league_members(league_code, league_score DESC);

-- ----------------------------------------------------------------------------
-- Tabla custom_league_history (archivo al finalizar)
-- ----------------------------------------------------------------------------
CREATE TABLE IF NOT EXISTS custom_league_history (
  id            UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  league_code   TEXT        NOT NULL,
  league_name   TEXT        NOT NULL,
  player_id     UUID        NOT NULL REFERENCES public_players(id) ON DELETE CASCADE,
  final_rank    INT         NOT NULL,
  final_score   BIGINT      NOT NULL,
  badge         TEXT,                        -- 'gold' / 'silver' / 'bronze'
  ended_at      TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  UNIQUE (league_code, player_id)
);

CREATE INDEX IF NOT EXISTS idx_clh_player ON custom_league_history(player_id);

-- ----------------------------------------------------------------------------
-- RLS
-- ----------------------------------------------------------------------------
ALTER TABLE custom_leagues          ENABLE ROW LEVEL SECURITY;
ALTER TABLE custom_league_members   ENABLE ROW LEVEL SECURITY;
ALTER TABLE custom_league_history   ENABLE ROW LEVEL SECURITY;

-- Lectura pública (cualquiera con el código puede ver la liga)
CREATE POLICY "custom_leagues_read_all"
  ON custom_leagues FOR SELECT
  USING (true);

CREATE POLICY "custom_league_members_read_all"
  ON custom_league_members FOR SELECT
  USING (true);

CREATE POLICY "custom_league_history_read_all"
  ON custom_league_history FOR SELECT
  USING (true);

-- Sólo cuentas premium pueden CREAR ligas (INSERT). Usamos service-role en
-- la edge function (`create-custom-league`) para validar el flag premium del
-- creator y luego insertar; aquí bloqueamos el insert directo desde clientes.
CREATE POLICY "custom_leagues_insert_service_only"
  ON custom_leagues FOR INSERT
  WITH CHECK (auth.role() = 'service_role');

CREATE POLICY "custom_leagues_update_service_only"
  ON custom_leagues FOR UPDATE
  USING (auth.role() = 'service_role');

CREATE POLICY "custom_leagues_delete_creator_or_service"
  ON custom_leagues FOR DELETE
  USING (
    auth.role() = 'service_role'
    OR creator_id IN (
      SELECT id FROM public_players WHERE auth_user_id = auth.uid()
    )
  );

-- Miembros: cualquiera puede insertarse a sí mismo si la liga existe y no
-- está finalizada y no se ha alcanzado el límite. Usamos también edge
-- function (`join-custom-league`) para esa lógica.
CREATE POLICY "custom_league_members_insert_service_only"
  ON custom_league_members FOR INSERT
  WITH CHECK (auth.role() = 'service_role');

CREATE POLICY "custom_league_members_update_service_only"
  ON custom_league_members FOR UPDATE
  USING (auth.role() = 'service_role');

CREATE POLICY "custom_league_members_delete_self_or_service"
  ON custom_league_members FOR DELETE
  USING (
    auth.role() = 'service_role'
    OR player_id IN (
      SELECT id FROM public_players WHERE auth_user_id = auth.uid()
    )
  );

CREATE POLICY "custom_league_history_insert_service"
  ON custom_league_history FOR INSERT
  WITH CHECK (auth.role() = 'service_role');

-- ----------------------------------------------------------------------------
-- Función: cerrar liga personalizada (manual o por edge function)
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION close_custom_league(p_code TEXT)
RETURNS TEXT AS $$
DECLARE
  v_league RECORD;
BEGIN
  SELECT * INTO v_league
  FROM custom_leagues
  WHERE code = p_code AND NOT is_finished
  FOR UPDATE;

  IF v_league IS NULL THEN
    RETURN 'liga no encontrada o ya finalizada';
  END IF;

  -- Archivar resultados
  INSERT INTO custom_league_history
    (league_code, league_name, player_id, final_rank, final_score, badge)
  SELECT
    m.league_code,
    v_league.name,
    m.player_id,
    ranked.rank_pos,
    m.league_score,
    CASE
      WHEN ranked.rank_pos = 1 THEN 'gold'
      WHEN ranked.rank_pos = 2 THEN 'silver'
      WHEN ranked.rank_pos = 3 THEN 'bronze'
      ELSE NULL
    END
  FROM custom_league_members m
  JOIN (
    SELECT
      player_id,
      ROW_NUMBER() OVER (ORDER BY league_score DESC) AS rank_pos
    FROM custom_league_members
    WHERE league_code = p_code
  ) ranked ON ranked.player_id = m.player_id
  WHERE m.league_code = p_code
  ON CONFLICT (league_code, player_id) DO NOTHING;

  UPDATE custom_leagues SET is_finished = TRUE WHERE code = p_code;

  RETURN 'liga ' || p_code || ' cerrada';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ----------------------------------------------------------------------------
-- RPC: añadir puntos del jugador a todas sus ligas personalizadas activas.
-- Llamado desde el cliente (vía Score sync edge function) tras cada
-- partida multijugador. Sólo afecta a ligas no finalizadas y dentro del
-- rango de fechas. Se acumula en `league_score`.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION add_score_to_active_custom_leagues(
  p_player_id UUID,
  p_points    INT
)
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
  affected INT;
BEGIN
  IF p_points <= 0 THEN
    RETURN 0;
  END IF;

  WITH updated AS (
    UPDATE custom_league_members m
    SET    league_score = league_score + p_points
    FROM   custom_leagues l
    WHERE  m.league_code = l.code
      AND  m.player_id   = p_player_id
      AND  l.is_finished = FALSE
      AND  l.starts_at  <= CURRENT_DATE
      AND  l.ends_at    >= CURRENT_DATE
    RETURNING m.league_code
  )
  SELECT count(*) INTO affected FROM updated;

  RETURN COALESCE(affected, 0);
END;
$$;

-- ----------------------------------------------------------------------------
-- RPC: cerrar todas las ligas que ya hayan vencido (ends_at < today).
-- Programable desde edge function o pg_cron cuando esté disponible.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION close_expired_custom_leagues()
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
  closed INT := 0;
  rec    RECORD;
BEGIN
  FOR rec IN
    SELECT code FROM custom_leagues
    WHERE NOT is_finished AND ends_at < CURRENT_DATE
  LOOP
    PERFORM close_custom_league(rec.code);
    closed := closed + 1;
  END LOOP;
  RETURN closed;
END;
$$;
