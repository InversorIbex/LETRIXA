-- ============================================================================
-- 025 — Puntuación competitiva: ganar suma, perder resta (con suelo de liga)
-- ----------------------------------------------------------------------------
-- Decisión 2026-06-12. En cabeza-a-cabeza (duelos y, más adelante, multi RT):
--   • Ganar suma puntos de temporada; perder resta.
--   • "Elo light": ganar a una liga superior da más; perder contra una liga
--     inferior resta más.
--   • SUELO DE LIGA: perder NUNCA baja tu season_score por debajo del suelo de
--     tu liga actual → coherente con el modelo B (solo se desciende de liga por
--     inactividad al cerrar temporada, nunca por perder).
--   • global_score (histórico de por vida) solo crece; las penalizaciones solo
--     afectan a season_score (la competición de la temporada).
--
-- Depende de get_league_floor (024) y get_league_for_score (013).
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Delta "Elo light" de un enfrentamiento, según la diferencia de ligas.
-- p_result: 'win' | 'lose' | 'draw'. Devuelve los puntos (con signo).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION competitive_match_delta(
  p_my_league  SMALLINT,
  p_opp_league SMALLINT,
  p_result     TEXT
)
RETURNS BIGINT AS $$
DECLARE
  -- diff > 0  → el rival es de liga superior (ganarle vale más, perder duele menos)
  -- diff < 0  → el rival es de liga inferior (ganarle vale menos, perder duele más)
  diff INT := COALESCE(p_opp_league, 1) - COALESCE(p_my_league, 1);
  d    INT;
BEGIN
  IF p_result = 'win' THEN
    d := 40 + diff * 8;          -- base +40
    d := GREATEST(15, LEAST(90, d));
  ELSIF p_result = 'lose' THEN
    d := -15 + diff * 4;         -- base -15
    d := GREATEST(-45, LEAST(-5, d));
  ELSE                            -- draw
    d := 10 + diff * 3;          -- base +10
    d := GREATEST(0, LEAST(25, d));
  END IF;
  RETURN d;
END;
$$ LANGUAGE plpgsql IMMUTABLE SET search_path = public, pg_temp;

-- ----------------------------------------------------------------------------
-- Aplica un delta competitivo a un jugador con SUELO de liga.
-- season_score nunca baja del suelo de su liga actual; global_score solo crece.
-- El trigger player_league_sync recalcula current_league a partir del nuevo
-- season_score (puede ASCENDER al ganar, nunca desciende al perder).
-- Devuelve el delta REAL aplicado (tras recortar por el suelo).
-- ----------------------------------------------------------------------------
CREATE OR REPLACE FUNCTION apply_competitive_delta(
  p_player_id UUID,
  p_delta     BIGINT
)
RETURNS BIGINT AS $$
DECLARE
  v_cur   BIGINT;
  v_floor BIGINT;
  v_new   BIGINT;
BEGIN
  SELECT season_score, get_league_floor(current_league)
    INTO v_cur, v_floor
  FROM public_players WHERE id = p_player_id;

  IF v_cur IS NULL THEN RETURN 0; END IF;

  v_new := v_cur + p_delta;
  IF v_new < v_floor THEN
    v_new := v_floor;  -- suelo: perder no te baja de liga
  END IF;

  UPDATE public_players
     SET season_score = v_new,
         global_score = global_score + GREATEST(p_delta, 0)
   WHERE id = p_player_id;

  RETURN v_new - v_cur;  -- delta efectivamente aplicado
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;
