-- 049: el cierre automático de temporada NUNCA ha funcionado.
--
-- Síntoma: al vencer la temporada (T1 el 2026-07-03, T2 el 2026-10-02) la app
-- se queda días enseñando "Temporada N · Cerrando..." sin insignias. La T1 se
-- acabó cerrando a mano desde el SQL Editor.
--
-- Causa: el paso 2 de close_season_manually() hacía `UPDATE public_players
-- SET season_score = ...` SIN WHERE. Supabase carga pg-safeupdate en las
-- sesiones de la API (PostgREST), que aborta cualquier UPDATE/DELETE sin WHERE
-- con "UPDATE requires a WHERE clause" — también dentro de funciones. Desde el
-- SQL Editor (y en las pruebas locales) esa extensión no está, por eso ahí
-- funcionaba. Además get-rankings ignoraba el `error` que devuelve rpc(), así
-- que el fallo no salía en ningún log.
--
-- Arreglo: misma función que la 045 con un WHERE explícito. La Edge Function
-- ahora registra el error y el workflow db-janitor intenta el cierre a diario
-- (falla en rojo si la RPC falla).
--
-- Tras aplicarla, cerrar la temporada atascada con:
--   SELECT close_season_manually();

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

  -- 1) Snapshot final + insignias del ranking global (top 1/3/10 por idioma)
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

  -- 1b) Clasificación final del RETO DIARIO + insignias al TOP 3 por idioma.
  --     Solo el podio lleva medalla: con 12 idiomas, dar hasta el 10º como en
  --     el global convertiría la insignia en asistencia, no en logro.
  WITH ranked_challenge AS (
    SELECT
      c.id,
      ROW_NUMBER() OVER (
        PARTITION BY c.language
        ORDER BY c.total_pts DESC, c.days_played DESC, c.updated_at ASC
      ) AS rank_pos
    FROM challenge_season_scores c
    WHERE c.season_id = active_season.id
      AND c.total_pts > 0
  )
  UPDATE challenge_season_scores c
  SET final_rank = rc.rank_pos,
      badge = CASE
                WHEN rc.rank_pos = 1 THEN 'gold'
                WHEN rc.rank_pos = 2 THEN 'silver'
                WHEN rc.rank_pos = 3 THEN 'bronze'
                ELSE NULL
              END
  FROM ranked_challenge rc
  WHERE rc.id = c.id;

  -- 2) Reinicio de carrera + descenso por inactividad.
  --    Cast ::SMALLINT explícito: el CASE devuelve integer y get_league_floor
  --    espera smallint (fix del 42883, migración 030).
  UPDATE public_players pp
  SET season_score = get_league_floor(
        (CASE
          WHEN (pp.last_played_at IS NULL
                OR pp.last_played_at < NOW() - (inactivity_days || ' days')::INTERVAL)
            THEN GREATEST(1, pp.current_league - 1)  -- inactivo: baja 1 liga
          ELSE pp.current_league                     -- activo: mantiene liga
        END)::SMALLINT
      )
  -- WHERE obligatorio: pg-safeupdate (activo en las llamadas vía API de
  -- Supabase) rechaza cualquier UPDATE sin WHERE. Afecta a todas las filas.
  WHERE pp.id IS NOT NULL;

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

-- Mismo blindaje que en 030: solo la Edge Function (service_role) la ejecuta.
REVOKE EXECUTE ON FUNCTION close_season_manually() FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION close_season_manually() TO service_role;
