-- ============================================================================
-- 010 — Función RPC para limpieza de free players inactivos
-- Llamada desde GitHub Actions cada domingo a las 3:00 UTC
-- ============================================================================

CREATE OR REPLACE FUNCTION cleanup_inactive_free_players()
RETURNS void AS $$
BEGIN
  DELETE FROM public_players
  WHERE account_type = 'free'
    AND last_played_at < NOW() - INTERVAL '100 days';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
