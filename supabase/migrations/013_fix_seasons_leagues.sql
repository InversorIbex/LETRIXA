-- ============================================================================
-- 013 — Fix temporadas y ligas
-- Revierte current_league a SMALLINT (1-6), recrea seasons/league_history
-- con columnas correctas y actualiza vistas y funciones
-- ============================================================================

-- Limpiar objetos de la migración 012
DROP FUNCTION IF EXISTS get_rankings(TEXT, UUID, TEXT) CASCADE;
DROP FUNCTION IF EXISTS close_season() CASCADE;
DROP TRIGGER  IF EXISTS trg_sync_player_league ON public_players;
DROP TRIGGER  IF EXISTS player_league_sync     ON public_players;
DROP VIEW     IF EXISTS ranking_global         CASCADE;
DROP VIEW     IF EXISTS ranking_daily_challenge CASCADE;
DROP TABLE    IF EXISTS league_history CASCADE;
DROP TABLE    IF EXISTS seasons        CASCADE;

-- ============================================================================
-- Revertir current_league TEXT → SMALLINT
-- Solo si la columna actual es de tipo TEXT (la 012 la convirtió)
-- Si ya es SMALLINT (012 no se aplicó), se omite
-- ============================================================================
DO $$
DECLARE
  col_type TEXT;
BEGIN
  SELECT data_type INTO col_type
  FROM information_schema.columns
  WHERE table_schema = 'public'
    AND table_name   = 'public_players'
    AND column_name  = 'current_league';

  IF col_type = 'text' THEN
    ALTER TABLE public_players ALTER COLUMN current_league DROP DEFAULT;

    ALTER TABLE public_players
      ALTER COLUMN current_league TYPE SMALLINT
      USING CASE current_league
        WHEN 'diamond'  THEN 6
        WHEN 'platinum' THEN 5
        WHEN 'gold'     THEN 4
        WHEN 'silver'   THEN 3
        WHEN 'bronze'   THEN 2
        ELSE 1
      END::SMALLINT;
  END IF;
END $$;

ALTER TABLE public_players
  ALTER COLUMN current_league SET DEFAULT 1;

-- ============================================================================
-- Tabla seasons
-- ============================================================================
CREATE TABLE seasons (
  id           SERIAL      PRIMARY KEY,
  name         TEXT        NOT NULL,
  started_at   DATE        NOT NULL,
  ends_at      DATE        NOT NULL,
  is_active    BOOLEAN     DEFAULT TRUE,
  created_at   TIMESTAMPTZ DEFAULT NOW()
);

INSERT INTO seasons (name, started_at, ends_at, is_active)
VALUES (
  'Temporada 1',
  CURRENT_DATE,
  CURRENT_DATE + INTERVAL '90 days',
  TRUE
);

-- ============================================================================
-- Tabla league_history
-- ============================================================================
CREATE TABLE league_history (
  id           UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  player_id    UUID        NOT NULL REFERENCES public_players(id) ON DELETE CASCADE,
  season_id    INT         NOT NULL REFERENCES seasons(id),
  final_league SMALLINT    NOT NULL,
  final_rank   INT,
  badge        TEXT,
  season_score BIGINT      DEFAULT 0,
  created_at   TIMESTAMPTZ DEFAULT NOW(),
  UNIQUE(player_id, season_id)
);

CREATE INDEX idx_lh_season_league
  ON league_history(season_id, final_league, season_score DESC);

ALTER TABLE league_history ENABLE ROW LEVEL SECURITY;
CREATE POLICY "league_history_read_all"
  ON league_history FOR SELECT USING (true);

-- ============================================================================
-- Función get_league_for_score (devuelve SMALLINT 1-6)
-- Ligas: 1=Arcilla 2=Bronce 3=Plata 4=Oro 5=Zafiro 6=Maestro
-- ============================================================================
DROP FUNCTION IF EXISTS get_league_for_score(BIGINT) CASCADE;
CREATE FUNCTION get_league_for_score(p_score BIGINT)
RETURNS SMALLINT AS $$
BEGIN
  RETURN CASE
    WHEN p_score >= 50000 THEN 6
    WHEN p_score >= 20000 THEN 5
    WHEN p_score >= 8000  THEN 4
    WHEN p_score >= 3000  THEN 3
    WHEN p_score >= 800   THEN 2
    ELSE 1
  END;
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- ============================================================================
-- Trigger: sincronizar current_league al cambiar season_score
-- ============================================================================
CREATE OR REPLACE FUNCTION sync_player_league()
RETURNS TRIGGER AS $$
BEGIN
  NEW.current_league := get_league_for_score(NEW.season_score);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER player_league_sync
  BEFORE UPDATE OF season_score ON public_players
  FOR EACH ROW EXECUTE FUNCTION sync_player_league();

-- Sincronizar ligas existentes
UPDATE public_players SET current_league = get_league_for_score(season_score);

-- ============================================================================
-- Vista ranking_global (top por idioma, temporada activa)
-- ============================================================================
CREATE VIEW ranking_global AS
SELECT
  pp.id            AS player_id,
  pp.display_name,
  pp.current_league,
  pp.season_score,
  pp.language,
  pp.account_type,
  ROW_NUMBER() OVER (
    PARTITION BY pp.language
    ORDER BY pp.season_score DESC
  ) AS rank_in_language
FROM public_players pp
WHERE pp.season_score > 0;

-- ============================================================================
-- Vista ranking_daily_challenge (reto de hoy por idioma)
-- ============================================================================
CREATE VIEW ranking_daily_challenge AS
SELECT
  pp.display_name,
  pp.current_league,
  pp.language,
  ds.challenge_pts,
  ds.challenge_attempt,
  ds.challenge_time_s,
  ds.date,
  ROW_NUMBER() OVER (
    PARTITION BY ds.language, ds.date
    ORDER BY
      ds.challenge_pts     DESC,
      ds.challenge_attempt ASC NULLS LAST,
      ds.challenge_time_s  ASC NULLS LAST
  ) AS rank_today
FROM daily_scores ds
JOIN public_players pp ON pp.id = ds.player_id
WHERE ds.challenge_pts > 0;

-- ============================================================================
-- Función para cerrar temporada manualmente (sin pg_cron)
-- Llamar cuando termine la temporada activa
-- ============================================================================
CREATE OR REPLACE FUNCTION close_season_manually()
RETURNS TEXT AS $$
DECLARE
  active_season RECORD;
BEGIN
  SELECT * INTO active_season
  FROM seasons
  WHERE is_active = TRUE AND ends_at <= CURRENT_DATE
  LIMIT 1;

  IF active_season IS NULL THEN
    RETURN 'No hay temporada activa que haya terminado aún';
  END IF;

  INSERT INTO league_history
    (player_id, season_id, final_league, final_rank, badge, season_score)
  SELECT
    pp.id,
    active_season.id,
    pp.current_league,
    ranked.rank_pos,
    CASE
      WHEN ranked.rank_pos = 1   THEN 'gold'
      WHEN ranked.rank_pos <= 3  THEN 'silver'
      WHEN ranked.rank_pos <= 10 THEN 'bronze'
      ELSE NULL
    END,
    pp.season_score
  FROM public_players pp
  JOIN (
    SELECT id,
           ROW_NUMBER() OVER (
             PARTITION BY language ORDER BY season_score DESC
           ) AS rank_pos
    FROM public_players WHERE season_score > 0
  ) ranked ON ranked.id = pp.id
  WHERE pp.season_score > 0
  ON CONFLICT (player_id, season_id) DO NOTHING;

  UPDATE seasons SET is_active = FALSE WHERE id = active_season.id;

  INSERT INTO seasons (name, started_at, ends_at, is_active)
  VALUES (
    'Temporada ' || (active_season.id + 1),
    CURRENT_DATE,
    CURRENT_DATE + INTERVAL '90 days',
    TRUE
  );

  UPDATE public_players SET season_score = 0;

  RETURN 'Temporada ' || active_season.id || ' cerrada OK';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- Para activar CRON cuando esté disponible en el plan:
-- SELECT cron.schedule('end-season', '0 2 * * 0', 'SELECT close_season_manually()');
