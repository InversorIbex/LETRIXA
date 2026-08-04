-- ============================================================================
-- 047 — Los ghosts necesitan un suelo: 3-4 recién llegados por idioma
-- ----------------------------------------------------------------------------
-- La 046 sembró a todo el mundo "ya rodado": el peor de cada idioma arrancaba
-- con miles de puntos de temporada y ELO de Bronce para arriba. Efecto no
-- buscado: el jugador REAL que se instala hoy aparece el último de una tabla en
-- la que nadie está empezando, y eso desanima igual que la tabla vacía.
--
-- A partir de aquí cada idioma tiene 3 o 4 ghosts en la parte de abajo:
-- INICIADOS de verdad (ELO 760-880, o sea liga 1, y unos cientos de puntos como
-- mucho), con cuenta creada hace pocos días. Así el recién llegado entra en
-- medio de gente de su nivel y tiene a quién adelantar la primera semana.
--
-- CÓMO SE MARCA: `public_players.ghost_tier` ('rookie' | 'regular'; NULL en los
-- humanos). No vale deducirlo del nivel del bot: `bot_profiles.level` decide lo
-- fuerte que juega en el 1v1 y eso NO se toca — un novato de la tabla puede
-- seguir siendo un rival 'medium' cuando te lo cruzas en el emparejamiento.
--
-- Los rookies no se gradúan: son el suelo permanente de la tabla. Su ELO orbita
-- 820 y sus puntos crecen a 0.40 del ritmo normal, así que un humano que juegue
-- un par de días los pasa — que es exactamente para lo que están.
-- ============================================================================

ALTER TABLE public.public_players
  ADD COLUMN IF NOT EXISTS ghost_tier TEXT;

DO $$
BEGIN
  ALTER TABLE public.public_players
    ADD CONSTRAINT public_players_ghost_tier_check
    CHECK (ghost_tier IS NULL OR ghost_tier IN ('rookie', 'regular'));
EXCEPTION
  WHEN duplicate_object THEN NULL;   -- la migración ya se aplicó antes
END $$;

-- Cuántos novatos por idioma: 3 o 4, fijo para cada idioma (no aleatorio: así
-- reaplicar la migración no cambia el reparto) pero distinto entre idiomas,
-- para que no se vea el patrón.
CREATE OR REPLACE FUNCTION public.ghost_rookie_count(p_language TEXT)
RETURNS INT AS $$
  SELECT 3 + (ascii(substr(p_language, 1, 1)) % 2);
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ── Ritmo y ELO objetivo, ahora con tier ────────────────────────────────────
-- Se sustituyen las de la 046 por versiones de dos argumentos (el segundo con
-- valor por defecto, así las llamadas antiguas de un solo argumento siguen
-- resolviendo).
DROP FUNCTION IF EXISTS public.ghost_level_factor(TEXT);
CREATE OR REPLACE FUNCTION public.ghost_level_factor(
  p_level TEXT,
  p_tier  TEXT DEFAULT 'regular'
)
RETURNS NUMERIC AS $$
  SELECT CASE
    WHEN p_tier = 'rookie' THEN 0.40   -- acaba de empezar: puntúa poco
    WHEN p_level = 'easy'   THEN 0.70
    WHEN p_level = 'medium' THEN 1.00
    WHEN p_level = 'hard'   THEN 1.30
    WHEN p_level = 'expert' THEN 1.60
    ELSE 1.00
  END;
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

DROP FUNCTION IF EXISTS public.ghost_target_elo(TEXT);
CREATE OR REPLACE FUNCTION public.ghost_target_elo(
  p_level TEXT,
  p_tier  TEXT DEFAULT 'regular'
)
RETURNS INT AS $$
  SELECT CASE
    WHEN p_tier = 'rookie' THEN 820    -- liga 1 (Iniciado), < 900
    WHEN p_level = 'easy'   THEN  900
    WHEN p_level = 'medium' THEN 1100
    WHEN p_level = 'hard'   THEN 1300
    WHEN p_level = 'expert' THEN 1460
    ELSE 1100
  END;
$$ LANGUAGE sql IMMUTABLE SET search_path = public, pg_temp;

-- ── Reparto de novatos ──────────────────────────────────────────────────────
-- Idempotente y correctivo a la vez: mira cuántos rookies tiene ya cada idioma
-- y completa hasta el objetivo, eligiendo siempre a los ghosts de nivel más
-- flojo. Solo toca la puntuación del que ACABA de pasar a novato, así que
-- llamarla mil veces no le borra el avance a nadie.
CREATE OR REPLACE FUNCTION public.apply_ghost_rookies()
RETURNS INT AS $$
DECLARE
  v_lang     RECORD;
  v_needed   INT;
  v_g        RECORD;
  v_season   INT;
  v_elo      INT;
  v_score    BIGINT;
  n_promoted INT := 0;
BEGIN
  SELECT s.id INTO v_season FROM public.seasons s WHERE s.is_active LIMIT 1;

  FOR v_lang IN
    SELECT pp.language,
           public.ghost_rookie_count(pp.language) AS target,
           COUNT(*) FILTER (WHERE pp.ghost_tier = 'rookie') AS current
      FROM public.public_players pp
     WHERE pp.is_synthetic
     GROUP BY pp.language
  LOOP
    v_needed := v_lang.target - v_lang.current::INT;
    CONTINUE WHEN v_needed <= 0;

    FOR v_g IN
      SELECT pp.id
        FROM public.public_players pp
        LEFT JOIN public.bot_profiles b ON b.player_id = pp.id
       WHERE pp.is_synthetic
         AND pp.language = v_lang.language
         AND pp.ghost_tier IS DISTINCT FROM 'rookie'
       ORDER BY CASE COALESCE(b.level, 'medium')
                  WHEN 'easy' THEN 1 WHEN 'medium' THEN 2
                  WHEN 'hard' THEN 3 ELSE 4
                END,
                pp.elo,
                pp.id
       LIMIT v_needed
    LOOP
      v_elo   := 760 + FLOOR(random() * 120)::INT;      -- 760-879 → liga 1
      v_score := 20 + FLOOR(random() * 330)::BIGINT;    -- unos cientos, no miles

      UPDATE public.public_players
         SET ghost_tier   = 'rookie',
             elo          = v_elo,
             elo_peak     = v_elo + FLOOR(random() * 20)::INT,
             elo_matches  = FLOOR(random() * 6)::INT,
             season_score = v_score,
             global_score = v_score + FLOOR(random() * 400)::BIGINT,
             created_at   = NOW() - ((2 + FLOOR(random() * 10)) || ' days')::INTERVAL
       WHERE id = v_g.id;

      -- El reto también empieza casi de cero: uno o dos días jugados.
      IF v_season IS NOT NULL THEN
        UPDATE public.challenge_season_scores c
           SET total_pts    = 40 + FLOOR(random() * 140)::INT,
               days_played  = 1 + FLOOR(random() * 3)::INT,
               best_pts     = 40 + FLOOR(random() * 50)::INT,
               perfect_days = FLOOR(random() * 2)::INT
         WHERE c.player_id = v_g.id
           AND c.season_id = v_season;
      END IF;

      n_promoted := n_promoted + 1;
    END LOOP;
  END LOOP;

  -- Todo ghost que no sea novato es 'regular' explícito: así el tick nunca
  -- depende de un NULL para decidir el ritmo.
  UPDATE public.public_players
     SET ghost_tier = 'regular'
   WHERE is_synthetic AND ghost_tier IS NULL;

  RETURN n_promoted;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ── El alta ahora reparte novatos al terminar ───────────────────────────────
-- Mismo cuerpo que en la 046; solo cambia el final (llamada a
-- apply_ghost_rookies) y que el ghost nuevo nace 'regular'.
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
  n_rookies      INT := 0;
BEGIN
  SELECT s.id, s.started_at INTO v_season_id, v_season_start
    FROM public.seasons s WHERE s.is_active LIMIT 1;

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
      (display_name, account_type, language, avatar, is_synthetic, ghost_tier,
       elo, elo_peak, elo_matches, global_score, season_score,
       last_played_at, created_at)
    VALUES (
      v_bot.display_name, 'free', v_bot.app_language, v_bot.avatar, TRUE, 'regular',
      v_elo,
      v_elo + FLOOR(random() * 45)::INT,
      5 + FLOOR(random() * 55)::INT,
      v_season_score + FLOOR(random() * 4000)::BIGINT,
      v_season_score,
      NOW() - (FLOOR(random() * 30) || ' hours')::INTERVAL,
      NOW() - ((10 + FLOOR(random() * 110)) || ' days')::INTERVAL
    )
    ON CONFLICT (display_name) DO NOTHING
    RETURNING id INTO v_id;

    IF v_id IS NULL THEN
      n_skipped := n_skipped + 1;
      CONTINUE;
    END IF;

    UPDATE public.bot_profiles SET player_id = v_id WHERE id = v_bot.id;
    n_created := n_created + 1;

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

  n_rookies := public.apply_ghost_rookies();

  RETURN jsonb_build_object(
    'created',            n_created,
    'skipped_name_taken', n_skipped,
    'new_rookies',        n_rookies,
    'total_ghosts',       (SELECT count(*) FROM public.public_players WHERE is_synthetic),
    'season_id',          v_season_id
  );
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

-- ── El tick, ahora consciente del tier ──────────────────────────────────────
-- Idéntico al de la 046 salvo que el factor de puntos y el ELO objetivo salen
-- de (nivel, tier): un novato suma ~0.40 de lo normal y orbita los 820.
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
           COALESCE(b.level, 'medium')     AS level,
           COALESCE(pp.ghost_tier, 'regular') AS tier,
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
    v_factor := public.ghost_level_factor(v_g.level, v_g.tier);

    v_gain  := ROUND((50 + random() * 200) * v_factor)::INT;
    v_multi := CASE WHEN random() < 0.5
                    THEN ROUND(v_gain * (0.3 + random() * 0.5))::INT
                    ELSE 0 END;
    v_solo  := v_gain - v_multi;

    PERFORM public.increment_player_scores(v_g.id, v_gain::BIGINT);
    n_points := n_points + v_gain;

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

    IF random() < 0.65 THEN
      v_target  := public.ghost_target_elo(v_g.level, v_g.tier);
      v_pwin    := 0.5 + LEAST(GREATEST((v_target - v_g.elo)::NUMERIC / 600, -0.20), 0.20);
      v_delta   := 7 + FLOOR(random() * 15)::INT;
      IF random() >= v_pwin THEN
        v_delta := -v_delta;
      END IF;

      v_new_elo := GREATEST(
                     public.elo_floor(),
                     LEAST(v_target + 200, v_g.elo + v_delta)
                   );

      UPDATE public.public_players
         SET elo         = v_new_elo,
             elo_peak    = GREATEST(elo_peak, v_new_elo),
             elo_matches = elo_matches + 1
       WHERE id = v_g.id;

      n_elo := n_elo + 1;
      IF    v_new_elo > v_g.elo THEN n_up   := n_up + 1;
      ELSIF v_new_elo < v_g.elo THEN n_down := n_down + 1;
      END IF;
    END IF;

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

-- ── Permisos (los de la 046 se pierden al recrear las funciones) ────────────
REVOKE EXECUTE ON FUNCTION public.seed_ghost_players(JSONB)        FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.seed_ghost_players(JSONB)        TO service_role;
REVOKE EXECUTE ON FUNCTION public.simulate_ghost_activity(NUMERIC) FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.simulate_ghost_activity(NUMERIC) TO service_role;
REVOKE EXECUTE ON FUNCTION public.apply_ghost_rookies()            FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.apply_ghost_rookies()            TO service_role;

-- ── Corrección de los ghosts YA sembrados por la 046 ────────────────────────
SELECT public.apply_ghost_rookies();
