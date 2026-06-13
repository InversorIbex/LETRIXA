-- ============================================================================
-- 024 — Temporadas: "reinicio de carrera" con descenso solo por inactividad
-- ----------------------------------------------------------------------------
-- Modelo B (elegido 2026-06-12). Al cerrar temporada YA NO se resetea a 0
-- (eso mandaba a todos a Arcilla = "plof") ni se relega por posición (injusto
-- con activos y recién ascendidos). Ahora:
--   1) Se otorgan insignias e historial igual que antes (top 1/3/10 por idioma).
--   2) ACTIVOS: mantienen su liga; season_score se reinicia al "suelo" de esa
--      liga → la carrera de la temporada empieza de cero pero conservan tier.
--   3) INACTIVOS (sin jugar en los últimos 30 días): bajan 1 liga y arrancan
--      en el suelo de la liga a la que descienden.
-- Nadie baja de liga por jugar/perder: el único descenso es por abandono.
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Helper: puntuación mínima ("suelo") de cada liga. Coherente con
-- get_league_for_score (013): al fijar season_score = suelo(L), el trigger
-- player_league_sync recalcula current_league = L.
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION get_league_floor(p_league SMALLINT)
RETURNS BIGINT AS $$
BEGIN
  RETURN CASE p_league
    WHEN 6 THEN 50000  -- Maestro
    WHEN 5 THEN 20000  -- Zafiro
    WHEN 4 THEN 8000   -- Oro
    WHEN 3 THEN 3000   -- Plata
    WHEN 2 THEN 800    -- Bronce
    ELSE 0             -- Arcilla
  END;
END;
$$ LANGUAGE plpgsql IMMUTABLE SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Cierre de temporada (reemplaza la versión de 013/023)
-- ----------------------------------------------------------------------------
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

  -- 1) Snapshot final + insignias (idéntico a la versión anterior)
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
  --    El trigger player_league_sync ajustará current_league a partir del
  --    nuevo season_score automáticamente.
  UPDATE public_players pp
  SET season_score = get_league_floor(
        CASE
          WHEN (pp.last_played_at IS NULL
                OR pp.last_played_at < NOW() - (inactivity_days || ' days')::INTERVAL)
            THEN GREATEST(1, (pp.current_league - 1)::SMALLINT)  -- inactivo: baja 1 liga
          ELSE pp.current_league                                 -- activo: mantiene liga
        END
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
