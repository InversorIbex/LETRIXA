-- 012_seasons_leagues.sql
-- Sistema de temporadas y ligas para LETRIXA
-- Ligas: Bronce, Plata, Oro, Platino, Diamante

-- ============================================================
-- MIGRAR current_league de SMALLINT a TEXT
-- (en 009_players_rankings.sql se definió como SMALLINT DEFAULT 1)
-- ============================================================

-- Eliminar vistas y tablas dependientes antes de alterar la columna
DROP VIEW  IF EXISTS ranking_global          CASCADE;
DROP VIEW  IF EXISTS ranking_daily_challenge CASCADE;
DROP TABLE IF EXISTS league_history          CASCADE;
DROP TABLE IF EXISTS seasons                 CASCADE;

ALTER TABLE public_players
  ALTER COLUMN current_league TYPE TEXT
  USING CASE current_league
    WHEN 5 THEN 'diamond'
    WHEN 4 THEN 'platinum'
    WHEN 3 THEN 'gold'
    WHEN 2 THEN 'silver'
    ELSE 'bronze'
  END;

ALTER TABLE public_players
  ALTER COLUMN current_league SET DEFAULT 'bronze';

-- ============================================================
-- TABLA SEASONS
-- ============================================================
CREATE TABLE IF NOT EXISTS seasons (
  id          SERIAL PRIMARY KEY,
  name        TEXT NOT NULL,             -- "Temporada 1 - Marzo 2026"
  start_date  DATE NOT NULL,
  end_date    DATE NOT NULL,
  is_active   BOOLEAN NOT NULL DEFAULT false
);

-- Solo puede haber una temporada activa
CREATE UNIQUE INDEX IF NOT EXISTS seasons_one_active
  ON seasons (is_active)
  WHERE is_active = true;

-- Temporada inicial
INSERT INTO seasons (name, start_date, end_date, is_active)
VALUES ('Temporada 1 - Marzo 2026', '2026-03-01', '2026-03-31', true)
ON CONFLICT DO NOTHING;

-- ============================================================
-- TABLA LEAGUE_HISTORY (historial por temporada)
-- ============================================================
CREATE TABLE IF NOT EXISTS league_history (
  id          BIGSERIAL PRIMARY KEY,
  player_id   UUID NOT NULL REFERENCES public_players(id) ON DELETE CASCADE,
  season_id   INT  NOT NULL REFERENCES seasons(id),
  league      TEXT NOT NULL,
  final_rank  INT,
  season_score BIGINT NOT NULL DEFAULT 0,
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  UNIQUE(player_id, season_id)
);

CREATE INDEX IF NOT EXISTS league_history_player_idx ON league_history(player_id);
CREATE INDEX IF NOT EXISTS league_history_season_idx ON league_history(season_id);

-- ============================================================
-- FUNCIÓN: asignar liga según puntuación de temporada
-- ============================================================
DROP FUNCTION IF EXISTS get_league_for_score(BIGINT);
CREATE OR REPLACE FUNCTION get_league_for_score(score BIGINT)
RETURNS TEXT
LANGUAGE plpgsql IMMUTABLE AS $$
BEGIN
  IF    score >= 50000 THEN RETURN 'diamond';
  ELSIF score >= 20000 THEN RETURN 'platinum';
  ELSIF score >= 8000  THEN RETURN 'gold';
  ELSIF score >= 2000  THEN RETURN 'silver';
  ELSE                      RETURN 'bronze';
  END IF;
END;
$$;

-- ============================================================
-- TRIGGER: actualizar current_league en public_players
-- cuando cambia season_score
-- ============================================================
CREATE OR REPLACE FUNCTION sync_player_league()
RETURNS TRIGGER
LANGUAGE plpgsql AS $$
BEGIN
  NEW.current_league := get_league_for_score(NEW.season_score);
  RETURN NEW;
END;
$$;

DROP TRIGGER IF EXISTS trg_sync_player_league ON public_players;
CREATE TRIGGER trg_sync_player_league
  BEFORE UPDATE OF season_score ON public_players
  FOR EACH ROW
  EXECUTE FUNCTION sync_player_league();

-- Sincronizar ligas existentes
UPDATE public_players
SET current_league = get_league_for_score(season_score);

-- ============================================================
-- VISTA: ranking_global (top 100 por global_score)
-- ============================================================
CREATE OR REPLACE VIEW ranking_global AS
SELECT
  p.id             AS player_id,
  p.display_name,
  p.global_score   AS score,
  p.current_league AS league,
  ROW_NUMBER() OVER (ORDER BY p.global_score DESC NULLS LAST) AS rank_pos
FROM public_players p
WHERE p.account_type IN ('free', 'premium')
ORDER BY p.global_score DESC NULLS LAST
LIMIT 100;

-- ============================================================
-- VISTA: ranking_daily_challenge (top 100 por challenge_pts del día)
-- Usa daily_scores del día actual
-- ============================================================
CREATE OR REPLACE VIEW ranking_daily_challenge AS
SELECT
  p.id             AS player_id,
  p.display_name,
  ds.challenge_pts AS score,
  p.current_league AS league,
  ROW_NUMBER() OVER (ORDER BY ds.challenge_pts DESC NULLS LAST) AS rank_pos
FROM daily_scores ds
JOIN public_players p ON p.id = ds.player_id
WHERE ds.date = CURRENT_DATE
ORDER BY ds.challenge_pts DESC NULLS LAST
LIMIT 100;

-- ============================================================
-- FUNCIÓN RPC: get_rankings
-- Llamada desde la Edge Function para evitar múltiples queries
-- ============================================================
CREATE OR REPLACE FUNCTION get_rankings(
  p_type      TEXT,      -- 'global' | 'daily' | 'league'
  p_player_id UUID DEFAULT NULL,
  p_league    TEXT DEFAULT NULL
)
RETURNS TABLE(
  player_id    UUID,
  display_name TEXT,
  score        BIGINT,
  league       TEXT,
  rank_pos     BIGINT
)
LANGUAGE plpgsql
SECURITY DEFINER AS $$
BEGIN
  IF p_type = 'global' THEN
    RETURN QUERY
      SELECT r.player_id, r.display_name, r.score, r.league, r.rank_pos
      FROM ranking_global r;

  ELSIF p_type = 'daily' THEN
    RETURN QUERY
      SELECT r.player_id, r.display_name, r.score, r.league, r.rank_pos
      FROM ranking_daily_challenge r;

  ELSIF p_type = 'league' THEN
    -- Rankings dentro de la misma liga
    RETURN QUERY
      SELECT
        p.id             AS player_id,
        p.display_name,
        p.season_score   AS score,
        p.current_league AS league,
        ROW_NUMBER() OVER (ORDER BY p.season_score DESC NULLS LAST) AS rank_pos
      FROM public_players p
      WHERE p.current_league = COALESCE(p_league, 'bronze')
      ORDER BY p.season_score DESC NULLS LAST
      LIMIT 100;
  END IF;
END;
$$;

-- ============================================================
-- FUNCIÓN RPC: close_season (llamar manualmente al fin de temporada)
-- ============================================================
CREATE OR REPLACE FUNCTION close_season()
RETURNS void
LANGUAGE plpgsql
SECURITY DEFINER AS $$
DECLARE
  v_season_id INT;
BEGIN
  -- Obtener temporada activa
  SELECT id INTO v_season_id FROM seasons WHERE is_active = true LIMIT 1;
  IF v_season_id IS NULL THEN RETURN; END IF;

  -- Guardar historial de ligas
  INSERT INTO league_history (player_id, season_id, league, season_score)
  SELECT
    p.id,
    v_season_id,
    p.current_league,
    p.season_score
  FROM public_players p
  ON CONFLICT (player_id, season_id) DO UPDATE
    SET league = EXCLUDED.league,
        season_score = EXCLUDED.season_score;

  -- Desactivar temporada
  UPDATE seasons SET is_active = false WHERE id = v_season_id;

  -- Resetear season_score de todos los jugadores
  UPDATE public_players SET season_score = 0;
END;
$$;

-- ============================================================
-- RLS en league_history
-- ============================================================
ALTER TABLE league_history ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can read league_history"
  ON league_history FOR SELECT
  USING (true);

CREATE POLICY "Service role manages league_history"
  ON league_history FOR ALL
  USING (auth.role() = 'service_role');

-- ============================================================
-- RLS en seasons (lectura pública)
-- ============================================================
ALTER TABLE seasons ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Anyone can read seasons"
  ON seasons FOR SELECT
  USING (true);

CREATE POLICY "Service role manages seasons"
  ON seasons FOR ALL
  USING (auth.role() = 'service_role');
