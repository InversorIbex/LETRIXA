-- ============================================================================
-- 046 — Jugadores de relleno ("ghosts") en los rankings
-- ----------------------------------------------------------------------------
-- PROBLEMA (2026-08-04): la base de usuarios real es minúscula por idioma (2 en
-- italiano, 1 en alemán…). Un ranking con dos filas no es un ranking: no da
-- nada que perseguir, y el jugador que entra el primer día se lleva la
-- impresión de que el juego está vacío y no vuelve.
--
-- SOLUCIÓN: un número VARIABLE de jugadores sintéticos por idioma que viven en
-- `public_players` como uno más y cuya puntuación se mueve dos veces al día
-- (GitHub Action `ghost-activity.yml`, porque pg_cron no está en este tier).
--
-- De dónde salen los nombres: del roster de bots del 1v1 (`bot_profiles`, 034).
-- Son los mismos nombres contra los que ya juegas al emparejarte, así que la
-- ficción es coherente: el rival que te ganó ayer aparece hoy en la tabla.
-- `bot_profiles.player_id` enlaza al bot con su identidad pública; los bots sin
-- enlazar (la mayoría: hay 45 por idioma) siguen siendo solo rivales de 1v1.
--
-- QUÉ SUMAN, y por qué separado:
--   • season_score / global_score → ranking Global. Solo sube.
--   • challenge_season_scores     → ranking del Reto Diario (045). Máx 1 al día
--     por ghost, tope 135 como cualquiera.
--   • elo                         → Liga. SUBE Y BAJA, con reversión hacia el
--     ELO objetivo de su nivel: un ghost 'easy' orbita 900 y uno 'expert' 1460,
--     nunca se escapa hacia arriba. La liga la recalcula el trigger de la 036.
--
-- CALIBRACIÓN: un ghost activo saca ~150-250 puntos al día, el equivalente a
-- UNA partida. Un humano que juegue a diario los pasa sin esfuerzo — que es
-- justo lo que se busca: ambiente, no un muro.
--
-- CONSECUENCIA CONOCIDA: al cerrar temporada, `close_season_manually` (045) no
-- distingue ghosts, así que un ghost puede llevarse insignia de TOP 3 en un
-- idioma flojo. Si algún día molesta, se arregla añadiendo `AND NOT
-- pp.is_synthetic` a los dos rankings de esa función.
--
-- NO se tocan: emparejamiento (los ghosts nunca entran en matchmaking_queue),
-- amigos (solo se añaden por código de invitación, no hay búsqueda por nombre)
-- ni duelos. Un ghost no es "invitable": no hay superficie donde un humano
-- pueda pedirle algo que no vaya a contestar.
-- ============================================================================

-- ── 1. Marca de jugador sintético ───────────────────────────────────────────
-- Columna propia y no un account_type nuevo: `account_type` tiene un CHECK
-- ('free'|'premium') del que cuelgan el límite diario, la compra y la limpieza,
-- y meter un tercer valor obligaría a revisar todo eso. El ghost ES una cuenta
-- free a todos los efectos; solo añadimos la bandera.
ALTER TABLE public.public_players
  ADD COLUMN IF NOT EXISTS is_synthetic BOOLEAN NOT NULL DEFAULT FALSE;

CREATE INDEX IF NOT EXISTS idx_pp_synthetic
  ON public.public_players(language) WHERE is_synthetic;

-- Enlace bot 1v1 → identidad pública en los rankings.
ALTER TABLE public.bot_profiles
  ADD COLUMN IF NOT EXISTS player_id UUID
    REFERENCES public.public_players(id) ON DELETE SET NULL;

CREATE INDEX IF NOT EXISTS idx_bot_profiles_player
  ON public.bot_profiles(player_id) WHERE player_id IS NOT NULL;

-- ── 2. Perfil de cada nivel ─────────────────────────────────────────────────
-- El nivel del bot (034) decide lo bueno que "es" el ghost: cuánto puntúa y
-- alrededor de qué ELO orbita. Así la tabla no sale plana: hay gente floja,
-- gente media y dos o tres cracks por idioma, como en cualquier ranking real.
CREATE OR REPLACE FUNCTION public.ghost_level_factor(p_level TEXT)
RETURNS NUMERIC AS $$
  SELECT CASE p_level
    WHEN 'easy'   THEN 0.70
    WHEN 'medium' THEN 1.00
    WHEN 'hard'   THEN 1.30
    WHEN 'expert' THEN 1.60
    ELSE 1.00
  END;
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ── OJO: dos formatos de código de idioma conviven en el proyecto ──────────
-- `bot_profiles` (034) y el CHECK de `game_rooms` (028) usan el código de
-- locale: 'en_US', 'en_GB', 'pt_BR', 'pt_PT'. En cambio `public_players.
-- language`, `daily_scores.language` y el parámetro `lang` con el que la app
-- pide los rankings usan el NOMBRE DEL ENUM de Dart: 'enUS', 'enGB', 'ptBR',
-- 'ptPT' (ver GameLanguage en boogle-app/lib/models/game_room.dart y el aviso
-- de bot_game_screen.dart). Los otros ocho idiomas se escriben igual en los dos
-- mundos.
--
-- Un ghost guardado como 'en_US' sería INVISIBLE: la app pide 'enUS' y no
-- encontraría a nadie. Esta función traduce del formato del roster al formato
-- que miran los rankings.
CREATE OR REPLACE FUNCTION public.ghost_app_language(p_language TEXT)
RETURNS TEXT AS $$
  SELECT CASE p_language
    WHEN 'en_US' THEN 'enUS'
    WHEN 'en_GB' THEN 'enGB'
    WHEN 'pt_BR' THEN 'ptBR'
    WHEN 'pt_PT' THEN 'ptPT'
    ELSE p_language
  END;
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ELO al que tiende cada nivel. El techo duro es objetivo+200, o sea 1660 para
-- un 'expert': por debajo de Rubí. Las divisiones altas siguen siendo terreno
-- exclusivo de personas.
CREATE OR REPLACE FUNCTION public.ghost_target_elo(p_level TEXT)
RETURNS INT AS $$
  SELECT CASE p_level
    WHEN 'easy'   THEN  900
    WHEN 'medium' THEN 1100
    WHEN 'hard'   THEN 1300
    WHEN 'expert' THEN 1460
    ELSE 1100
  END;
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ── 3. Alta de ghosts ───────────────────────────────────────────────────────
-- Cuántos por idioma: número VARIABLE y distinto en cada uno, para que no se
-- note el patrón. Se puede volver a llamar con otro reparto para AMPLIAR (por
-- ejemplo cuando entren usuarios de verdad en un idioma y haga falta más
-- fondo): es idempotente, solo da de alta los que falten.
--
--   SELECT seed_ghost_players('{"de":14,"it":10}'::jsonb);
--
-- El orden de elección es determinista (por nivel intercalado: 1 fácil, 1
-- medio, 1 difícil, 1 experto, 2 fáciles…), así que ampliar de 8 a 12 respeta
-- los 8 que ya existen y añade los 4 siguientes.
--
-- Las claves valen en los dos formatos ('enUS' o 'en_US'): se buscan primero
-- tal cual están en el roster y luego traducidas.
CREATE OR REPLACE FUNCTION public.seed_ghost_players(
  p_counts JSONB DEFAULT '{
    "es": 8, "enUS": 11, "enGB": 7, "fr": 9,  "de": 9, "it": 6,
    "ptBR": 10, "ptPT": 6, "nl": 7, "id": 8, "tr": 8, "pl": 7
  }'::JSONB
)
RETURNS JSONB AS $$
DECLARE
  v_season_id    INT;
  v_season_start DATE;
  v_days         INT;
  v_bot          RECORD;
  v_id           UUID;
  v_elo          INT;
  v_factor       NUMERIC;
  v_season_score BIGINT;
  v_days_played  INT;
  v_total_pts    INT;
  n_created      INT := 0;
  n_skipped      INT := 0;
BEGIN
  SELECT s.id, s.started_at INTO v_season_id, v_season_start
    FROM public.seasons s WHERE s.is_active LIMIT 1;

  -- Historia de salida proporcional a lo que lleva abierta la temporada (tope
  -- 45 días): si la temporada empezó ayer, los ghosts empiezan casi a cero, no
  -- con un pasado imposible.
  v_days := LEAST(GREATEST(COALESCE(CURRENT_DATE - v_season_start, 7), 1), 45);

  FOR v_bot IN
    WITH lvl AS (
      SELECT b.id, b.language, b.display_name, b.avatar, b.level, b.player_id,
             ROW_NUMBER() OVER (PARTITION BY b.language, b.level ORDER BY b.id)
               AS n_in_level,
             CASE b.level
               WHEN 'easy' THEN 1 WHEN 'medium' THEN 2
               WHEN 'hard' THEN 3 ELSE 4
             END AS lvl_ord
        FROM public.bot_profiles b
    ), ordered AS (
      SELECT lvl.*,
             ROW_NUMBER() OVER (
               PARTITION BY lvl.language ORDER BY lvl.n_in_level, lvl.lvl_ord
             ) AS pick_order
        FROM lvl
    )
    SELECT o.id,
           o.language,
           public.ghost_app_language(o.language) AS app_language,
           o.display_name, o.avatar, o.level
      FROM ordered o
     WHERE o.player_id IS NULL
       AND o.pick_order <= COALESCE(
             (p_counts ->> o.language)::INT,
             (p_counts ->> public.ghost_app_language(o.language))::INT,
             0)
     ORDER BY o.language, o.pick_order
  LOOP
    v_id     := NULL;
    v_factor := public.ghost_level_factor(v_bot.level);
    v_elo    := GREATEST(
                  public.elo_floor(),
                  public.ghost_target_elo(v_bot.level) - 70 + FLOOR(random() * 140)::INT
                );
    v_season_score := ROUND(v_days * (35 + random() * 130) * v_factor)::BIGINT;

    INSERT INTO public.public_players
      (display_name, account_type, language, avatar, is_synthetic,
       elo, elo_peak, elo_matches, global_score, season_score,
       last_played_at, created_at)
    VALUES (
      v_bot.display_name, 'free', v_bot.app_language, v_bot.avatar, TRUE,
      v_elo,
      v_elo + FLOOR(random() * 45)::INT,
      5 + FLOOR(random() * 55)::INT,
      v_season_score + FLOOR(random() * 4000)::BIGINT,   -- global ≥ temporada
      v_season_score,
      NOW() - (FLOOR(random() * 30) || ' hours')::INTERVAL,
      NOW() - ((10 + FLOOR(random() * 110)) || ' days')::INTERVAL
    )
    -- Si un humano ya se llama así (los nombres son NOMBRE-XXX en los dos
    -- casos), ese bot se queda sin identidad pública y seguimos: nunca le
    -- pisamos el nombre a nadie.
    ON CONFLICT (display_name) DO NOTHING
    RETURNING id INTO v_id;

    IF v_id IS NULL THEN
      n_skipped := n_skipped + 1;
      CONTINUE;
    END IF;

    UPDATE public.bot_profiles SET player_id = v_id WHERE id = v_bot.id;
    n_created := n_created + 1;

    -- Arranque del ranking del Reto: `last_date` en el pasado para que el
    -- primer tick de hoy pueda sumarles.
    IF v_season_id IS NOT NULL THEN
      v_days_played := GREATEST(1, FLOOR(random() * v_days * 0.7)::INT);
      v_total_pts   := ROUND(v_days_played * (45 + random() * 55 * v_factor))::INT;

      INSERT INTO public.challenge_season_scores
        (player_id, season_id, language, total_pts, days_played, best_pts,
         perfect_days, last_date)
      VALUES (
        v_id, v_season_id, v_bot.app_language, v_total_pts, v_days_played,
        LEAST(135, ROUND(60 + random() * 75)::INT),
        FLOOR(v_days_played * random() * 0.35)::INT,
        CURRENT_DATE - 1 - FLOOR(random() * 2)::INT
      )
      ON CONFLICT (player_id, season_id, language) DO NOTHING;
    END IF;
  END LOOP;

  RETURN jsonb_build_object(
    'created',            n_created,
    'skipped_name_taken', n_skipped,
    'total_ghosts',       (SELECT count(*) FROM public.public_players WHERE is_synthetic),
    'season_id',          v_season_id
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ── 4. El tick: una "sesión de juego" de los ghosts ─────────────────────────
-- Lo llama la GitHub Action dos veces al día. Cada ghost decide por su cuenta
-- si juega en este pase (p_play_chance): con 2 pases al 55%, ~80% de ellos
-- aparecen algún momento del día y el resto descansa. Que no jueguen todos
-- todos los días es lo que hace que la tabla se mueva como una de verdad.
CREATE OR REPLACE FUNCTION public.simulate_ghost_activity(
  p_play_chance NUMERIC DEFAULT 0.55
)
RETURNS JSONB AS $$
DECLARE
  v_chance     NUMERIC := LEAST(GREATEST(COALESCE(p_play_chance, 0.55), 0), 1);
  v_season_id  INT;
  v_g          RECORD;
  v_factor     NUMERIC;
  v_target     INT;
  v_delta      INT;
  v_new_elo    INT;
  v_gain       INT;
  v_solo       INT;
  v_multi      INT;
  v_cpts       INT;
  v_attempt    SMALLINT;
  v_pwin       NUMERIC;
  n_played     INT    := 0;
  n_challenge  INT    := 0;
  n_elo        INT    := 0;
  n_up         INT    := 0;
  n_down       INT    := 0;
  n_points     BIGINT := 0;
BEGIN
  SELECT s.id INTO v_season_id FROM public.seasons s WHERE s.is_active LIMIT 1;

  FOR v_g IN
    SELECT pp.id,
           pp.language,
           pp.elo,
           COALESCE(b.level, 'medium') AS level,
           c.last_date
      FROM public.public_players pp
      LEFT JOIN public.bot_profiles b
             ON b.player_id = pp.id
      LEFT JOIN public.challenge_season_scores c
             ON c.player_id = pp.id
            AND c.season_id = v_season_id
            AND c.language  = pp.language
     WHERE pp.is_synthetic
  LOOP
    CONTINUE WHEN random() >= v_chance;

    n_played := n_played + 1;
    v_factor := public.ghost_level_factor(v_g.level);

    -- ── Puntos del ranking global ──────────────────────────────────────────
    -- 35-400 según nivel: el orden de magnitud de UNA partida.
    v_gain  := ROUND((50 + random() * 200) * v_factor)::INT;
    v_multi := CASE WHEN random() < 0.5
                    THEN ROUND(v_gain * (0.3 + random() * 0.5))::INT
                    ELSE 0 END;
    v_solo  := v_gain - v_multi;

    PERFORM public.increment_player_scores(v_g.id, v_gain::BIGINT);
    n_points := n_points + v_gain;

    -- ── Reto diario: como mucho uno al día ─────────────────────────────────
    -- El guard por fecha lo comprobamos AQUÍ además de en la RPC: así el
    -- segundo pase del día no gasta llamada, y el contador que devolvemos no
    -- miente sobre cuántos retos se han sumado.
    v_cpts    := 0;
    v_attempt := NULL;
    IF v_season_id IS NOT NULL
       AND v_g.last_date IS DISTINCT FROM CURRENT_DATE
       AND random() < 0.85
    THEN
      v_cpts    := LEAST(135, ROUND(40 + random() * (55 + 45 * v_factor))::INT);
      v_attempt := (1 + FLOOR(random() * 4))::SMALLINT;

      PERFORM public.add_challenge_season_points(
        v_g.id, v_g.language, v_cpts, CURRENT_DATE, v_attempt
      );
      n_challenge := n_challenge + 1;
    END IF;

    -- ── Huella en daily_scores ─────────────────────────────────────────────
    -- Ningún ranking lee ya de aquí (045), pero es el historial diario del
    -- jugador: si un ghost no dejara filas, cualquier consulta futura sobre
    -- daily_scores los delataría por ausencia. db_janitor lo purga a 30 días.
    INSERT INTO public.daily_scores
      (player_id, date, language, challenge_pts, challenge_attempt,
       solo_pts, multi_pts, multi_wins)
    VALUES
      (v_g.id, CURRENT_DATE, v_g.language, v_cpts, v_attempt,
       v_solo, v_multi,
       CASE WHEN v_multi > 0 AND random() < 0.5 THEN 1 ELSE 0 END)
    ON CONFLICT (player_id, date, language) DO UPDATE
      SET challenge_pts     = GREATEST(daily_scores.challenge_pts, EXCLUDED.challenge_pts),
          challenge_attempt = COALESCE(daily_scores.challenge_attempt, EXCLUDED.challenge_attempt),
          solo_pts          = daily_scores.solo_pts  + EXCLUDED.solo_pts,
          multi_pts         = daily_scores.multi_pts + EXCLUDED.multi_pts,
          multi_wins        = daily_scores.multi_wins + EXCLUDED.multi_wins;

    -- ── ELO: a veces suma, a veces resta ───────────────────────────────────
    -- Solo en ~2 de cada 3 sesiones, porque el ELO únicamente se mueve en
    -- multijugador. La probabilidad de ganar se inclina hacia su ELO objetivo
    -- (±20% como mucho), así que un ghost puede tener rachas de varios días
    -- subiendo o bajando pero siempre acaba volviendo a su sitio.
    IF random() < 0.65 THEN
      v_target  := public.ghost_target_elo(v_g.level);
      v_pwin    := 0.5 + LEAST(GREATEST((v_target - v_g.elo)::NUMERIC / 600, -0.20), 0.20);
      v_delta   := 7 + FLOOR(random() * 15)::INT;      -- 7-21, como un ELO real
      IF random() >= v_pwin THEN
        v_delta := -v_delta;
      END IF;

      v_new_elo := GREATEST(
                     public.elo_floor(),
                     LEAST(v_target + 200, v_g.elo + v_delta)
                   );

      UPDATE public.public_players
         SET elo         = v_new_elo,               -- el trigger 036 recoloca la liga
             elo_peak    = GREATEST(elo_peak, v_new_elo),
             elo_matches = elo_matches + 1
       WHERE id = v_g.id;

      n_elo := n_elo + 1;
      IF    v_new_elo > v_g.elo THEN n_up   := n_up + 1;
      ELSIF v_new_elo < v_g.elo THEN n_down := n_down + 1;
      END IF;
    END IF;

    -- "Última vez jugando" repartida en las últimas 4 h: si todos tuvieran el
    -- mismo timestamp al minuto, la lista de amigos y la presencia cantarían.
    UPDATE public.public_players
       SET last_played_at = NOW() - (FLOOR(random() * 240) || ' minutes')::INTERVAL
     WHERE id = v_g.id;
  END LOOP;

  RETURN jsonb_build_object(
    'ran_at',          NOW(),
    'play_chance',     v_chance,
    'ghosts_total',    (SELECT count(*) FROM public.public_players WHERE is_synthetic),
    'played',          n_played,
    'points_awarded',  n_points,
    'challenges',      n_challenge,
    'elo_matches',     n_elo,
    'elo_up',          n_up,
    'elo_down',        n_down,
    'season_id',       v_season_id
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ── 5. Blindaje: solo el service_role (GitHub Action) ───────────────────────
REVOKE EXECUTE ON FUNCTION public.seed_ghost_players(JSONB)      FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.seed_ghost_players(JSONB)      TO service_role;
REVOKE EXECUTE ON FUNCTION public.simulate_ghost_activity(NUMERIC) FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.simulate_ghost_activity(NUMERIC) TO service_role;

-- ── 6. La limpieza no puede llevarse a los ghosts ───────────────────────────
-- `cleanup_inactive_free_players` (017) borra cuentas free sin jugar. Un ghost
-- es 'free' y su last_played_at lo mantiene al día el tick… hasta el día que la
-- Action falle un par de meses seguidos y la limpieza se lleve el decorado
-- entero. Se excluyen explícitamente. (Se conserva el search_path que le fijó
-- la 023.)
CREATE OR REPLACE FUNCTION public.cleanup_inactive_free_players(p_days INT DEFAULT 90)
RETURNS INT
LANGUAGE plpgsql
SECURITY DEFINER SET search_path = public, pg_temp AS $$
DECLARE
  affected INT;
BEGIN
  WITH deleted AS (
    DELETE FROM public_players
    WHERE  account_type = 'free'
      AND  NOT is_synthetic
      AND  (last_played_at IS NULL OR last_played_at < NOW() - (p_days || ' days')::INTERVAL)
    RETURNING id
  )
  SELECT count(*) INTO affected FROM deleted;

  RETURN COALESCE(affected, 0);
END;
$$;

-- ── 7. Alta inicial ─────────────────────────────────────────────────────────
-- 96 ghosts repartidos por los 12 idiomas. Idempotente: si la migración se
-- reaplica, no duplica a nadie.
SELECT public.seed_ghost_players();
