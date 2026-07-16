-- ============================================================================
-- 036 — La liga pasa a derivar del ELO
-- ----------------------------------------------------------------------------
-- Hasta ahora la liga salía de `season_score`, que suma TODO lo que haces
-- (práctica, reto diario, multijugador). Eso mide cuánto juegas, no cómo juegas:
-- con suficiente tiempo libre cualquiera llegaba a Maestro. El ELO (032/033)
-- mide lo segundo, y solo se mueve en partidas MULTIJUGADOR (tiempo real, bot
-- del emparejamiento con la mitad de peso y tope de 1500, y duelos).
--
-- A partir de aquí:
--   • current_league := elo_to_league(elo)   ← el trigger nuevo
--   • el ranking global ordena por ELO
--   • season_score sigue existiendo (es el histórico de actividad y lo que
--     alimenta el ranking de temporada), pero YA NO decide la liga.
--
-- Escalera (11 ligas, antes 6). Se amplía por arriba porque la anterior se
-- acababa demasiado pronto: alguien bueno tocaba techo y se quedaba sin nada
-- que perseguir. El bot del emparejamiento no puede empujarte por encima de
-- 1500 (elo_bot_ceiling), así que de Zafiro para arriba solo se sube ganando a
-- personas — que es justo lo que queremos premiar.
--
--    1 Iniciado       < 900
--    2 Aprendiz    900 – 999
--    3 Bronce     1000 – 1149
--    4 Plata      1150 – 1299
--    5 Oro        1300 – 1499
--    6 Zafiro     1500 – 1799
--    7 Rubí       1800 – 2199
--    8 Diamante   2200 – 2699
--    9 Maestro    2700 – 3499
--   10 Gran Maestro 3500 – 4999
--   11 Leyenda      ≥ 5000
-- ============================================================================

CREATE OR REPLACE FUNCTION public.elo_to_league(p_elo INT)
RETURNS SMALLINT AS $$
BEGIN
  RETURN CASE
    WHEN p_elo >= 5000 THEN 11
    WHEN p_elo >= 3500 THEN 10
    WHEN p_elo >= 2700 THEN 9
    WHEN p_elo >= 2200 THEN 8
    WHEN p_elo >= 1800 THEN 7
    WHEN p_elo >= 1500 THEN 6
    WHEN p_elo >= 1300 THEN 5
    WHEN p_elo >= 1150 THEN 4
    WHEN p_elo >= 1000 THEN 3
    WHEN p_elo >=  900 THEN 2
    ELSE 1
  END;
END;
$$ LANGUAGE plpgsql IMMUTABLE SET search_path = public, pg_temp;

-- ── Trigger: la liga sigue al ELO ───────────────────────────────────────────
-- El viejo trigger (012/013) recalculaba current_league en cada UPDATE de
-- season_score. Hay que QUITARLO: si no, la siguiente partida de práctica
-- pisaría la liga que acaba de fijar el ELO.
DROP TRIGGER IF EXISTS trg_sync_player_league ON public.public_players;

CREATE OR REPLACE FUNCTION public.sync_league_from_elo()
RETURNS TRIGGER AS $$
BEGIN
  NEW.current_league := public.elo_to_league(NEW.elo);
  RETURN NEW;
END;
$$ LANGUAGE plpgsql SET search_path = public, pg_temp;

DROP TRIGGER IF EXISTS trg_sync_league_from_elo ON public.public_players;
CREATE TRIGGER trg_sync_league_from_elo
  BEFORE INSERT OR UPDATE OF elo ON public.public_players
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_league_from_elo();

-- Recolocar a todo el mundo en la liga que le toca por su ELO real.
UPDATE public.public_players
   SET current_league = public.elo_to_league(elo)
 WHERE current_league IS DISTINCT FROM public.elo_to_league(elo);

-- ── Ranking global por ELO ──────────────────────────────────────────────────
-- Antes: ordenaba por season_score y excluía a quien tuviera 0 puntos. Ahora
-- ordena por ELO y exige haber jugado al menos una partida con ELO aplicado:
-- sin ese filtro, la tabla se llenaría de cuentas recién creadas empatadas a
-- 1000 que no han jugado nunca.
DROP VIEW IF EXISTS public.ranking_global;
CREATE VIEW public.ranking_global AS
SELECT
  pp.id            AS player_id,
  pp.display_name,
  pp.current_league,
  pp.elo,
  pp.elo_peak,
  pp.elo_matches,
  pp.season_score,
  pp.language,
  pp.account_type,
  ROW_NUMBER() OVER (
    PARTITION BY pp.language
    ORDER BY pp.elo DESC, pp.elo_peak DESC, pp.display_name
  ) AS rank_in_language
FROM public.public_players pp
WHERE pp.elo_matches > 0;

ALTER VIEW public.ranking_global SET (security_invoker = true);
GRANT SELECT ON public.ranking_global TO anon, authenticated, service_role;

-- ── Cierre de temporada: reset suave del ELO ────────────────────────────────
-- La relegación suave de la 024/025 trabajaba sobre season_score (te dejaba en
-- el suelo de tu liga). Con la liga colgando del ELO, lo que hay que suavizar
-- al cerrar temporada es el ELO: acercarlo un 25% a 1000. Así el que estaba
-- arriba sigue arriba (no se pierde lo logrado), pero la tabla se comprime y
-- una temporada nueva vuelve a ser competida.
CREATE OR REPLACE FUNCTION public.soft_reset_elo()
RETURNS VOID AS $$
  UPDATE public.public_players
     SET elo = GREATEST(
                 public.elo_floor(),
                 ROUND(1000 + (elo - 1000) * 0.75)::INT
               )
   WHERE elo_matches > 0;
$$ LANGUAGE sql SECURITY DEFINER SET search_path = public, pg_temp;

REVOKE EXECUTE ON FUNCTION public.soft_reset_elo() FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.soft_reset_elo() TO service_role;
