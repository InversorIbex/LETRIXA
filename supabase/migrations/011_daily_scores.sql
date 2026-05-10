-- ============================================================================
-- 011 — Tabla daily_scores: puntuación diaria por jugador y modo
-- ============================================================================

CREATE TABLE IF NOT EXISTS daily_scores (
  id                 UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  player_id          UUID        NOT NULL REFERENCES public_players(id) ON DELETE CASCADE,
  date               DATE        NOT NULL DEFAULT CURRENT_DATE,
  language           TEXT        NOT NULL DEFAULT 'es',

  -- Reto diario
  challenge_pts      INTEGER     DEFAULT 0,
  challenge_attempt  SMALLINT,            -- 1-5, null si no completó
  challenge_time_s   INTEGER,             -- segundos, interno para desempate

  -- Partidas individuales (clásico + infinito + explorador acumulados)
  solo_pts           INTEGER     DEFAULT 0,

  -- Multijugador
  multi_pts          INTEGER     DEFAULT 0,
  multi_wins         SMALLINT    DEFAULT 0,

  -- Total del día (suma de todos los modos)
  total_pts          INTEGER     GENERATED ALWAYS AS
                       (COALESCE(challenge_pts,0) +
                        COALESCE(solo_pts,0) +
                        COALESCE(multi_pts,0)) STORED,

  created_at         TIMESTAMPTZ DEFAULT NOW(),
  updated_at         TIMESTAMPTZ DEFAULT NOW(),

  UNIQUE(player_id, date, language)
);

-- Índices para rankings rápidos
CREATE INDEX IF NOT EXISTS idx_ds_language_date_challenge
  ON daily_scores(language, date, challenge_pts DESC);
CREATE INDEX IF NOT EXISTS idx_ds_player_date
  ON daily_scores(player_id, date);

-- RLS: lectura pública (rankings), escritura solo via Edge Function (service_role)
ALTER TABLE daily_scores ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "daily_scores_read_all" ON daily_scores;
CREATE POLICY "daily_scores_read_all"
  ON daily_scores FOR SELECT USING (true);

-- Trigger para updated_at
CREATE OR REPLACE FUNCTION update_updated_at()
RETURNS TRIGGER AS $$
BEGIN NEW.updated_at = NOW(); RETURN NEW; END;
$$ LANGUAGE plpgsql;

DROP TRIGGER IF EXISTS daily_scores_updated_at ON daily_scores;
CREATE TRIGGER daily_scores_updated_at
  BEFORE UPDATE ON daily_scores
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ============================================================================
-- Función RPC para incrementar scores atómicamente en public_players
-- ============================================================================
CREATE OR REPLACE FUNCTION increment_player_scores(
  p_player_id UUID,
  p_delta     BIGINT
)
RETURNS VOID AS $$
BEGIN
  UPDATE public_players
  SET global_score = global_score + p_delta,
      season_score = season_score + p_delta
  WHERE id = p_player_id;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
