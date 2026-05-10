-- ============================================================================
-- 009 — Players públicos (free + premium) para rankings
-- ============================================================================

CREATE TABLE IF NOT EXISTS public_players (
  id               UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  display_name     TEXT        NOT NULL UNIQUE,          -- "MANU-3K7"
  account_type     TEXT        NOT NULL DEFAULT 'free'
                   CHECK (account_type IN ('free', 'premium')),
  device_id        TEXT,                                 -- solo free
  auth_user_id     UUID        REFERENCES auth.users(id) ON DELETE SET NULL,  -- solo premium
  language         TEXT        NOT NULL DEFAULT 'es',
  last_played_at   TIMESTAMPTZ DEFAULT NOW(),
  global_score     BIGINT      DEFAULT 0,
  season_score     BIGINT      DEFAULT 0,
  current_league   SMALLINT    DEFAULT 1,
  created_at       TIMESTAMPTZ DEFAULT NOW()
);

-- Índices
CREATE INDEX IF NOT EXISTS idx_pp_language_season
  ON public_players(language, season_score DESC);
CREATE INDEX IF NOT EXISTS idx_pp_display_name
  ON public_players(display_name);
CREATE INDEX IF NOT EXISTS idx_pp_type_last_played
  ON public_players(account_type, last_played_at);
CREATE INDEX IF NOT EXISTS idx_pp_auth_user_id
  ON public_players(auth_user_id);

-- RLS
ALTER TABLE public_players ENABLE ROW LEVEL SECURITY;

-- Lectura pública (para rankings)
CREATE POLICY "public_players_read_all"
  ON public_players FOR SELECT USING (true);

-- Inserción y actualización: solo via Edge Function con service_role → bypassean RLS.

-- ============================================================================
-- CRON JOB — Borrar free players inactivos (100+ días sin jugar)
-- DESACTIVADO: pg_cron no disponible en este tier de Supabase
-- Para activarlo en el futuro (tier Pro+):
-- SELECT cron.schedule(
--   'cleanup-inactive-free-players',
--   '0 3 * * 0',
--   $$
--     DELETE FROM public_players
--     WHERE account_type = 'free'
--       AND last_played_at < NOW() - INTERVAL '100 days';
--   $$
-- );
-- ============================================================================
