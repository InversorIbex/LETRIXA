-- ============================================================================
-- 038 — Dos marcadores distintos, cada uno en su sitio
-- ----------------------------------------------------------------------------
-- La 036 se pasó de frenada: metió el ELO también en el ranking GLOBAL, y ahí no
-- pinta nada. Son dos cosas distintas y el jugador entiende las dos:
--
--   • PUNTOS (global_score / season_score) → cuánto has jugado y cómo te ha ido.
--     Solo suben. Es el ranking Global de toda la vida.
--   • ELO                                   → cómo de bueno eres AHORA. Sube y
--     baja. Es la liga y el ranking de ELO.
--
-- Dos arreglos:
--   1. ranking_global vuelve a ordenar por season_score (el filtro elo_matches>0
--      de la 036 lo dejaba VACÍO para todo el que no hubiera jugado aún una
--      partida multijugador: la inmensa mayoría).
--   2. Las partidas multijugador ahora también dan PUNTOS. Antes solo daban ELO,
--      así que jugar al multijugador no movía el ranking global — que es
--      justamente el modo que más debería moverlo.
-- ============================================================================

-- ── 1. Ranking global: por puntos, como siempre ─────────────────────────────
DROP VIEW IF EXISTS public.ranking_global;
CREATE VIEW public.ranking_global AS
SELECT
  pp.id            AS player_id,
  pp.display_name,
  pp.current_league,          -- la liga sigue derivando del ELO (036)
  pp.elo,
  pp.elo_peak,
  pp.elo_matches,
  pp.season_score,
  pp.language,
  pp.account_type,
  ROW_NUMBER() OVER (
    PARTITION BY pp.language
    ORDER BY pp.season_score DESC, pp.elo DESC, pp.display_name
  ) AS rank_in_language
FROM public.public_players pp
WHERE pp.season_score > 0;

ALTER VIEW public.ranking_global SET (security_invoker = true);
GRANT SELECT ON public.ranking_global TO anon, authenticated, service_role;

-- ── 2. Puntos por partida multijugador ──────────────────────────────────────
-- Va en un TRIGGER sobre `matches` y no dentro de record_match/record_realtime_
-- match: así vale para los tres tipos de partida (tiempo real, bot y duelo) sin
-- tocar tres funciones grandes, y es imposible que una ruta nueva se olvide de
-- dar puntos.
--
-- Fórmula: los puntos de las palabras que encontraste + una prima por ganar.
-- La prima contra un BOT es la mitad: el bot es relleno cuando no hay nadie, y
-- no queremos que farmear bots sea la vía rápida al ranking global.
--
-- Los duelos ya reparten puntos por su cuenta (submit-duel-score llama a
-- increment_player_scores), así que aquí se excluyen: contarlos otra vez sería
-- pagarlos dos veces.
CREATE OR REPLACE FUNCTION public.award_match_points()
RETURNS TRIGGER AS $$
DECLARE
  v_bonus_win INT := CASE WHEN NEW.kind = 'bot' THEN 25 ELSE 50 END;
BEGIN
  IF NEW.kind = 'duel' THEN
    RETURN NEW;
  END IF;

  -- Jugador A (siempre humano).
  PERFORM public.increment_player_scores(
    NEW.player_a,
    (NEW.score_a + CASE WHEN NEW.result_a = 'win' THEN v_bonus_win ELSE 0 END)::BIGINT
  );

  -- Jugador B: solo si es humano (en las partidas contra bot es NULL).
  IF NEW.player_b IS NOT NULL THEN
    PERFORM public.increment_player_scores(
      NEW.player_b,
      (NEW.score_b + CASE WHEN NEW.result_a = 'lose' THEN v_bonus_win ELSE 0 END)::BIGINT
    );
  END IF;

  RETURN NEW;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

DROP TRIGGER IF EXISTS trg_award_match_points ON public.matches;
CREATE TRIGGER trg_award_match_points
  AFTER INSERT ON public.matches
  FOR EACH ROW
  EXECUTE FUNCTION public.award_match_points();
