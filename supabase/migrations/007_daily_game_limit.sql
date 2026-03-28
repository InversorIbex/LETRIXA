-- Migration 007: Límite diario de partidas multijugador para usuarios FREE
-- Tabla de contadores por jugador por día + función RPC para incremento atómico

-- ============================================================================
-- 1 — Tabla daily_game_counts
-- ============================================================================

CREATE TABLE IF NOT EXISTS daily_game_counts (
  id           UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  player_id    TEXT        NOT NULL,  -- TEXT porque FREE users no tienen UUID en profiles
  game_date    DATE        NOT NULL DEFAULT CURRENT_DATE,
  count        INTEGER     NOT NULL DEFAULT 0,
  created_at   TIMESTAMPTZ DEFAULT NOW(),
  updated_at   TIMESTAMPTZ DEFAULT NOW(),

  UNIQUE(player_id, game_date)
);

CREATE INDEX IF NOT EXISTS idx_daily_counts_player_date
  ON daily_game_counts(player_id, game_date);

-- ============================================================================
-- 2 — Función RPC para incremento atómico (SECURITY DEFINER → bypasa RLS)
-- ============================================================================

CREATE OR REPLACE FUNCTION increment_game_count(p_player_id TEXT, p_date DATE)
RETURNS void AS $$
BEGIN
  INSERT INTO daily_game_counts (player_id, game_date, count)
  VALUES (p_player_id, p_date, 1)
  ON CONFLICT (player_id, game_date)
  DO UPDATE SET
    count      = daily_game_counts.count + 1,
    updated_at = NOW();
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- 3 — Actualizar cleanup para incluir daily_game_counts (> 2 días)
-- ============================================================================

CREATE OR REPLACE FUNCTION cleanup_old_multiplayer_data()
RETURNS void AS $$
BEGIN
  -- El orden importa: primero las tablas hijas (FK), luego las padres
  DELETE FROM game_results
    WHERE created_at < NOW() - INTERVAL '24 hours';

  DELETE FROM room_players
    WHERE joined_at < NOW() - INTERVAL '24 hours';

  DELETE FROM game_rounds
    WHERE started_at < NOW() - INTERVAL '24 hours';

  DELETE FROM game_rooms
    WHERE created_at < NOW() - INTERVAL '24 hours';

  -- Limpiar contadores de días anteriores (no necesitamos histórico)
  DELETE FROM daily_game_counts
    WHERE game_date < CURRENT_DATE - INTERVAL '2 days';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;

-- ============================================================================
-- 4 — RLS: cada player solo puede ver/modificar sus propios contadores
-- ============================================================================

ALTER TABLE daily_game_counts ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Players manage own counts" ON daily_game_counts;

CREATE POLICY "Players manage own counts" ON daily_game_counts
  FOR ALL USING (player_id = current_setting('app.player_id', TRUE));
