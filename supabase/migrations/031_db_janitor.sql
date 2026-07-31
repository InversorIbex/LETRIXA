-- ============================================================================
-- 031 — db_janitor(): limpieza consolidada de datos efímeros
-- ----------------------------------------------------------------------------
-- Auditoría 2026-07-04 (857 player_words, 103 game_rooms desde 2025-12-26,
-- 56 en 'waiting'): las funciones de limpieza existían (007, 010, 017, 018,
-- 021) pero NADA las ejecutaba:
--   • pg_cron no está disponible en este tier.
--   • La limpieza cliente (RoomCleanupService / _cleanupOldRooms) dejó de
--     funcionar en silencio cuando 018 quitó el DELETE anon sobre game_rooms
--     (el catch solo hace debugPrint).
--   • Solo hay GitHub Actions para inactive players, custom leagues y duelos.
-- Esta función unifica todas las purgas pendientes en un único RPC pensado
-- para llamarse a diario desde GitHub Actions (db-janitor.yml) con
-- service_role. Devuelve un JSONB con los recuentos borrados.
--
-- Retenciones:
--   game_rooms (+hijas)      → 'finished' o >24 h  (igual que 007/017)
--   daily_game_counts        → >2 días             (igual que 007)
--   daily_scores             → >30 días  (desde la migración 045 el ranking del
--                              reto NO se calcula aquí sino en
--                              challenge_season_scores, que esta limpieza no
--                              toca; estos 30 d son solo margen de historial)
--   custom_leagues+members   → finalizadas hace >30 días (el archivo queda
--                              en custom_league_history, que no se toca)
--   submission_rate_limits   → >7 días             (igual que 018)
-- Los duelos ya los purga expire-duels (GitHub Action diaria) vía
-- purge_old_expired_duels(); no se duplican aquí.
-- ============================================================================

CREATE OR REPLACE FUNCTION db_janitor()
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public, pg_temp AS $$
DECLARE
  n_words   INT; n_rounds  INT; n_players INT; n_results INT; n_rooms INT;
  n_counts  INT; n_scores  INT; n_leagues INT; n_limits  INT;
BEGIN
  -- ── 1. Multijugador: salas 'finished' o de más de 24 h ────────────────────
  -- Los hijos se borran explícitamente ANTES que game_rooms porque room_players
  -- y game_rounds vienen del esquema original (001-004) y no está garantizado
  -- el ON DELETE CASCADE (player_words sí lo tiene, migración 015).
  WITH doomed AS (
    SELECT code FROM game_rooms
    WHERE status = 'finished' OR created_at < NOW() - INTERVAL '24 hours'
  ), d AS (
    DELETE FROM player_words WHERE room_code IN (SELECT code FROM doomed)
    RETURNING 1
  ) SELECT count(*) INTO n_words FROM d;

  WITH doomed AS (
    SELECT code FROM game_rooms
    WHERE status = 'finished' OR created_at < NOW() - INTERVAL '24 hours'
  ), d AS (
    DELETE FROM game_rounds WHERE room_code IN (SELECT code FROM doomed)
    RETURNING 1
  ) SELECT count(*) INTO n_rounds FROM d;

  WITH doomed AS (
    SELECT code FROM game_rooms
    WHERE status = 'finished' OR created_at < NOW() - INTERVAL '24 hours'
  ), d AS (
    DELETE FROM room_players WHERE room_code IN (SELECT code FROM doomed)
    RETURNING 1
  ) SELECT count(*) INTO n_players FROM d;

  -- game_results no tiene room_code garantizado: purga por edad (patrón 007).
  WITH d AS (
    DELETE FROM game_results WHERE created_at < NOW() - INTERVAL '24 hours'
    RETURNING 1
  ) SELECT count(*) INTO n_results FROM d;

  WITH d AS (
    DELETE FROM game_rooms
    WHERE status = 'finished' OR created_at < NOW() - INTERVAL '24 hours'
    RETURNING 1
  ) SELECT count(*) INTO n_rooms FROM d;

  -- ── 2. Contadores de límite diario: solo se consulta el día en curso ──────
  WITH d AS (
    DELETE FROM daily_game_counts WHERE game_date < CURRENT_DATE - 2
    RETURNING 1
  ) SELECT count(*) INTO n_counts FROM d;

  -- ── 3. daily_scores: histórico corto; el ranking ya no sale de aquí (045) ──
  WITH d AS (
    DELETE FROM daily_scores WHERE date < CURRENT_DATE - 30
    RETURNING 1
  ) SELECT count(*) INTO n_scores FROM d;

  -- ── 4. Ligas personalizadas finalizadas hace >30 días ─────────────────────
  -- custom_league_members cae por ON DELETE CASCADE (016). El histórico con
  -- rank/score/badge queda en custom_league_history para siempre.
  WITH d AS (
    DELETE FROM custom_leagues
    WHERE is_finished AND ends_at < CURRENT_DATE - 30
    RETURNING 1
  ) SELECT count(*) INTO n_leagues FROM d;

  -- ── 5. Rate limits de envío de puntuaciones ────────────────────────────────
  WITH d AS (
    DELETE FROM submission_rate_limits WHERE submitted_at < NOW() - INTERVAL '7 days'
    RETURNING 1
  ) SELECT count(*) INTO n_limits FROM d;

  RETURN jsonb_build_object(
    'player_words',           n_words,
    'game_rounds',            n_rounds,
    'room_players',           n_players,
    'game_results',           n_results,
    'game_rooms',             n_rooms,
    'daily_game_counts',      n_counts,
    'daily_scores',           n_scores,
    'custom_leagues',         n_leagues,
    'submission_rate_limits', n_limits
  );
END;
$$;

-- Solo el service_role (GitHub Action) puede ejecutarla.
REVOKE EXECUTE ON FUNCTION db_janitor() FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION db_janitor() TO service_role;
