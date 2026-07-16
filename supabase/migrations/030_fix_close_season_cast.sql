-- ============================================================================
-- 030 — Fix: close_season_manually fallaba con 42883 al cerrar temporada
-- ----------------------------------------------------------------------------
-- Bug detectado 2026-07-04 al terminar la Temporada 1 (ends_at 2026-07-03):
-- en 024, el CASE que elige la liga mezcla GREATEST(1, ...) (integer) con
-- current_league (smallint) → el resultado es integer, y Postgres no hace
-- downcast implícito integer→smallint al resolver llamadas a funciones:
--   ERROR 42883: function get_league_floor(integer) does not exist
-- La Edge Function get-rankings capturaba el error (console.warn) y seguía,
-- por lo que la temporada nunca se cerraba y la app mostraba "Cerrando...".
-- Único cambio funcional: cast explícito ::SMALLINT sobre el CASE completo.
-- ============================================================================

CREATE OR REPLACE FUNCTION close_season_manually()
RETURNS TEXT AS $$
DECLARE
  active_season RECORD;
  -- Ventana de inactividad para considerar a un jugador "abandonado".
  inactivity_days CONSTANT INT := 30;
BEGIN
  SELECT * INTO active_season
  FROM seasons
  WHERE is_active = TRUE AND ends_at <= CURRENT_DATE
  LIMIT 1;

  IF active_season IS NULL THEN
    RETURN 'No hay temporada activa que haya terminado aún';
  END IF;

  -- 1) Snapshot final + insignias (top 1/3/10 por idioma)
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

  -- 2) Reinicio de carrera + descenso por inactividad.
  --    Cast ::SMALLINT explícito: el CASE devuelve integer y get_league_floor
  --    espera smallint (fix del 42883).
  UPDATE public_players pp
  SET season_score = get_league_floor(
        (CASE
          WHEN (pp.last_played_at IS NULL
                OR pp.last_played_at < NOW() - (inactivity_days || ' days')::INTERVAL)
            THEN GREATEST(1, pp.current_league - 1)  -- inactivo: baja 1 liga
          ELSE pp.current_league                     -- activo: mantiene liga
        END)::SMALLINT
      );

  -- 3) Cerrar temporada activa y abrir la siguiente
  UPDATE seasons SET is_active = FALSE WHERE id = active_season.id;

  INSERT INTO seasons (name, started_at, ends_at, is_active)
  VALUES (
    'Temporada ' || (active_season.id + 1),
    CURRENT_DATE,
    CURRENT_DATE + INTERVAL '90 days',
    TRUE
  );

  RETURN 'Temporada ' || active_season.id || ' cerrada (reinicio de carrera) OK';
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Hardening: el GRANT por defecto a PUBLIC permitía ejecutar este RPC con la
-- clave anon (verificado 2026-07-04). Solo la Edge Function get-rankings
-- (service_role) debe poder cerrarla; la app Flutter nunca la llama.
-- ----------------------------------------------------------------------------
REVOKE EXECUTE ON FUNCTION close_season_manually() FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION close_season_manually() TO service_role;
