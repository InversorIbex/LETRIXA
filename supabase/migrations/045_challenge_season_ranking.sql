-- ============================================================================
-- 045 — El ranking del Reto Diario pasa a ser ACUMULADO POR TEMPORADA
-- ----------------------------------------------------------------------------
-- Problema (detectado 2026-07-31): el ranking del reto era una ventana móvil de
-- 7 días calculada en la Edge Function `get-rankings` sumando `daily_scores`.
-- Con ventana móvil la puntuación BAJA sola: cada día que entra hace caer al
-- día que sale, así que un jugador que juega todos los días ve su marcador
-- retroceder sin entender por qué. Un ranking cuya puntuación baja por el paso
-- del tiempo (y no por lo que haces) no se puede leer.
--
-- Además la ventana de 7 días no encajaba con nada más del juego: la liga, los
-- puntos globales y las insignias van por TEMPORADA (90 días).
--
-- A partir de aquí:
--   • Los puntos del reto se ACUMULAN durante toda la temporada.
--   • Al cerrar la temporada NO se borran: la fila queda con su `season_id`,
--     que es a la vez el histórico y el reinicio (la temporada nueva arranca
--     con filas nuevas a 0).
--   • El TOP 3 de cada IDIOMA se lleva insignia (gold/silver/bronze) igual que
--     el ranking global, pero en su propia competición.
--
-- Por qué una tabla y no seguir sumando `daily_scores`: `db_janitor` (031)
-- borra `daily_scores` a los 30 días y la temporada dura 90, así que sumar de
-- ahí perdería dos tercios de la temporada en silencio. Y sumar 90 días de
-- filas en cada apertura del ranking es un escaneo que crece con los usuarios;
-- aquí es un índice y una fila por jugador/temporada/idioma.
-- ============================================================================

-- ── 1. Tabla de acumulado por temporada ─────────────────────────────────────
CREATE TABLE IF NOT EXISTS challenge_season_scores (
  id            UUID        DEFAULT gen_random_uuid() PRIMARY KEY,
  player_id     UUID        NOT NULL REFERENCES public_players(id) ON DELETE CASCADE,
  season_id     INT         NOT NULL REFERENCES seasons(id),
  language      TEXT        NOT NULL,

  total_pts     INTEGER     NOT NULL DEFAULT 0,  -- suma de la temporada
  days_played   INTEGER     NOT NULL DEFAULT 0,  -- retos completados
  best_pts      INTEGER     NOT NULL DEFAULT 0,  -- mejor reto de la temporada
  perfect_days  INTEGER     NOT NULL DEFAULT 0,  -- resueltos al 1er intento
  last_date     DATE,                            -- último día contabilizado

  -- Se rellenan al cerrar la temporada (close_season_manually).
  final_rank    INTEGER,
  badge         TEXT,

  created_at    TIMESTAMPTZ DEFAULT NOW(),
  updated_at    TIMESTAMPTZ DEFAULT NOW(),

  UNIQUE(player_id, season_id, language)
);

-- Orden exacto del ranking (mismos criterios que la vista y el cierre).
CREATE INDEX IF NOT EXISTS idx_css_season_lang_pts
  ON challenge_season_scores(season_id, language, total_pts DESC, days_played DESC);

-- Insignias del jugador (pantalla de Logros).
CREATE INDEX IF NOT EXISTS idx_css_player_badge
  ON challenge_season_scores(player_id) WHERE badge IS NOT NULL;

ALTER TABLE challenge_season_scores ENABLE ROW LEVEL SECURITY;
DROP POLICY IF EXISTS "challenge_season_scores_read_all" ON challenge_season_scores;
CREATE POLICY "challenge_season_scores_read_all"
  ON challenge_season_scores FOR SELECT USING (true);
-- Sin política de escritura: solo entra por la RPC SECURITY DEFINER de abajo.

DROP TRIGGER IF EXISTS challenge_season_scores_updated_at ON challenge_season_scores;
CREATE TRIGGER challenge_season_scores_updated_at
  BEFORE UPDATE ON challenge_season_scores
  FOR EACH ROW EXECUTE FUNCTION update_updated_at();

-- ── 2. Acumular puntos de un reto ───────────────────────────────────────────
-- La llama `submit-daily-score` (service_role) después de aceptar el envío.
-- El límite de 1 reto/día/idioma ya lo aplica la Edge Function; aquí va la
-- red de seguridad: el tope de 135 puntos y el guard por fecha, para que un
-- reintento del mismo día no pueda sumar dos veces.
CREATE OR REPLACE FUNCTION add_challenge_season_points(
  p_player_id UUID,
  p_language  TEXT,
  p_pts       INT,
  p_date      DATE     DEFAULT CURRENT_DATE,
  p_attempt   SMALLINT DEFAULT NULL
)
-- Devuelve el acumulado de la temporada tras sumar (0 si no se sumó nada).
RETURNS INT AS $$
DECLARE
  v_season_id INT;
  v_pts       INT := LEAST(GREATEST(COALESCE(p_pts, 0), 0), 135);
  v_total     INT;
BEGIN
  IF v_pts <= 0 THEN
    RETURN 0;
  END IF;

  SELECT s.id INTO v_season_id FROM seasons s WHERE s.is_active LIMIT 1;
  IF v_season_id IS NULL THEN
    RETURN 0;                     -- sin temporada abierta no hay competición
  END IF;

  INSERT INTO challenge_season_scores AS c
    (player_id, season_id, language, total_pts, days_played, best_pts,
     perfect_days, last_date)
  VALUES
    (p_player_id, v_season_id, p_language, v_pts, 1, v_pts,
     CASE WHEN p_attempt = 1 THEN 1 ELSE 0 END, p_date)
  ON CONFLICT (player_id, season_id, language) DO UPDATE
    SET total_pts    = c.total_pts   + EXCLUDED.total_pts,
        days_played  = c.days_played + 1,
        best_pts     = GREATEST(c.best_pts, EXCLUDED.best_pts),
        perfect_days = c.perfect_days + EXCLUDED.perfect_days,
        last_date    = EXCLUDED.last_date
    -- Guard: el mismo día no puede contarse dos veces.
    WHERE c.last_date IS DISTINCT FROM EXCLUDED.last_date;

  SELECT c.total_pts INTO v_total
  FROM challenge_season_scores c
  WHERE c.player_id = p_player_id
    AND c.season_id = v_season_id
    AND c.language  = p_language;

  RETURN COALESCE(v_total, 0);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

REVOKE EXECUTE ON FUNCTION add_challenge_season_points(UUID, TEXT, INT, DATE, SMALLINT)
  FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION add_challenge_season_points(UUID, TEXT, INT, DATE, SMALLINT)
  TO service_role;

-- ── 3. Vista del ranking (temporada activa incluida) ────────────────────────
-- Desempate: más puntos → más días jugados → quien lo consiguió antes. El
-- tercer criterio evita que dos empatados se intercambien de sitio en cada
-- refresco (y premia al que llegó primero, que es lo justo).
DROP VIEW IF EXISTS public.ranking_challenge_season;
CREATE VIEW public.ranking_challenge_season AS
SELECT
  c.season_id,
  c.language,
  c.player_id,
  pp.display_name,
  pp.avatar,
  pp.current_league,
  c.total_pts,
  c.days_played,
  c.best_pts,
  c.perfect_days,
  ROW_NUMBER() OVER (
    PARTITION BY c.season_id, c.language
    ORDER BY c.total_pts DESC, c.days_played DESC, c.updated_at ASC
  )::INT AS rank_in_language
FROM public.challenge_season_scores c
JOIN public.public_players pp ON pp.id = c.player_id
WHERE c.total_pts > 0;

ALTER VIEW public.ranking_challenge_season SET (security_invoker = true);
GRANT SELECT ON public.ranking_challenge_season TO anon, authenticated, service_role;

-- ── 4. Backfill de la temporada en curso ────────────────────────────────────
-- Rescata lo que quede en `daily_scores` (retención de 30 días) desde el inicio
-- de la temporada activa, para que el cambio no le borre a nadie lo jugado.
INSERT INTO challenge_season_scores
  (player_id, season_id, language, total_pts, days_played, best_pts,
   perfect_days, last_date)
SELECT
  ds.player_id,
  s.id,
  ds.language,
  SUM(ds.challenge_pts)::INT,
  COUNT(*)::INT,
  MAX(ds.challenge_pts)::INT,
  COUNT(*) FILTER (WHERE ds.challenge_attempt = 1)::INT,
  MAX(ds.date)
FROM daily_scores ds
JOIN seasons s ON s.is_active
JOIN public_players pp ON pp.id = ds.player_id
WHERE ds.challenge_pts > 0
  AND ds.date >= s.started_at
GROUP BY ds.player_id, s.id, ds.language
ON CONFLICT (player_id, season_id, language) DO NOTHING;

-- ── 5. Cierre de temporada: también reparte insignias del reto ──────────────
-- Copia de 030 (fix del cast ::SMALLINT incluido) + un paso nuevo (1b) que
-- congela la clasificación del reto y da medalla al TOP 3 de cada idioma.
-- No hace falta borrar nada: la temporada siguiente estrena filas con su
-- `season_id`, así que el reinicio es automático y el histórico se conserva.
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

-- Mismo blindaje que en 030: solo la Edge Function (service_role) la ejecuta.
REVOKE EXECUTE ON FUNCTION close_season_manually() FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION close_season_manually() TO service_role;
