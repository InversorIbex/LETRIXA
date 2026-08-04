-- ============================================================================
-- 048 — Los nombres de los bots no podían existir: se ajustan a la regla real
-- ----------------------------------------------------------------------------
-- La 034 dijo "mismo formato de nombre que un jugador real (NOMBRE-XXX)" pero
-- nadie comprobó la regla de verdad, que la aplica `register-free-player`:
--
--     ^[A-Z][A-Z0-9]{3,7}$   para la base  → 4-8 caracteres
--     sufijo = 2 DÍGITOS + 1 LETRA en cualquier orden, sin I ni O
--                                          → '3K7', 'K37', '73K'…
--
-- Medido sobre el roster (540 bots):
--   • 39 bases imposibles: 30 demasiado cortas ('LEO', 'MAX', 'IVY', 'ANA'…)
--     y 9 demasiado largas ('ALESSANDRO', 'KRZYSZTOF', 'VALENTINA'…).
--   • 466 sufijos imposibles (86%): la 034 los sacaba de un alfabeto de 32
--     caracteres, así que salían cosas como 'TZ4' (dos letras) o 'CRX' (tres).
--
-- Daba igual mientras los bots solo aparecían un instante en el 1v1. Desde la
-- 046 son también las filas del ranking, al lado de nombres de personas: 78 de
-- los 96 ghosts llevaban un nombre que ningún jugador podría teclear. Es el
-- detalle que delata el decorado.
--
-- Aquí se renombra el roster entero al formato correcto y se arrastra el cambio
-- a los ghosts enlazados, para que el rival del 1v1 y la fila del ranking sigan
-- siendo la misma persona. Al final se añade un CHECK: si alguien regenera la
-- 034 sin respetar la regla, la migración falla en vez de colar 540 nombres
-- imposibles otra vez.
-- ============================================================================

-- ── Sufijo con el formato del jugador real ──────────────────────────────────
-- Copia exacta de generateSuffix() de `register-free-player`: dos dígitos y una
-- letra, barajados, sin I ni O (se confunden con 1 y 0).
CREATE OR REPLACE FUNCTION public.player_style_suffix()
RETURNS TEXT AS $$
  SELECT string_agg(ch, '' ORDER BY random())
    FROM (VALUES
      (FLOOR(random() * 10)::INT::TEXT),
      (FLOOR(random() * 10)::INT::TEXT),
      (substr('ABCDEFGHJKLMNPQRSTUVWXYZ', 1 + FLOOR(random() * 23)::INT, 1))
    ) AS t(ch);
$$ LANGUAGE sql VOLATILE SET search_path = public, pg_temp;

-- ── Renombrado ──────────────────────────────────────────────────────────────
-- Las bases imposibles se cambian por otro nombre REAL del mismo idioma (no se
-- truncan: 'ALESSAND' no lo pondría nadie). Las que ya cumplían se conservan;
-- de esas solo cambia el sufijo.
CREATE OR REPLACE FUNCTION public.fix_bot_roster_names()
RETURNS INT AS $$
DECLARE
  v_ok_pattern CONSTANT TEXT :=
    '^[A-Z][A-Z0-9]{3,7}-([0-9]{2}[A-HJ-NP-Z]|[0-9][A-HJ-NP-Z][0-9]|[A-HJ-NP-Z][0-9]{2})$';
  v_b        RECORD;
  v_base     TEXT;
  v_new      TEXT;
  v_try      INT;
  v_free     BOOLEAN;
  n_renamed  INT := 0;
BEGIN
  FOR v_b IN
    SELECT b.id, b.language, b.display_name, b.player_id,
           split_part(b.display_name, '-', 1) AS base
      FROM public.bot_profiles b
     ORDER BY b.id
  LOOP
    v_base := NULL;
    SELECT m.new_base INTO v_base
      FROM (VALUES
        ('de',    'MAX',        'MAXIM'),
        ('de',    'MIA',        'MAILIN'),
        ('de',    'PIA',        'PAULINE'),
        ('de',    'TIM',        'TIMON'),
        ('en_GB', 'AVA',        'AVERY'),
        ('en_GB', 'IVY',        'IMOGEN'),
        ('en_GB', 'LEO',        'LEWIS'),
        ('en_GB', 'MIA',        'MAISIE'),
        ('en_US', 'AVA',        'AVERY'),
        ('en_US', 'IVY',        'IMOGEN'),
        ('en_US', 'LEO',        'LEWIS'),
        ('en_US', 'MIA',        'MAISIE'),
        ('es',    'LEO',        'LEANDRO'),
        ('es',    'NOA',        'NOELIA'),
        ('fr',    'LEA',        'LEANE'),
        ('fr',    'LOU',        'LOUANE'),
        ('fr',    'ZOE',        'ZELIE'),
        ('id',    'AYU',        'AYUNDA'),
        ('it',    'ALESSANDRO', 'SANDRO'),
        ('it',    'FRANCESCO',  'FRANCO'),
        ('nl',    'CAS',        'CASPER'),
        ('nl',    'EVA',        'EVELIEN'),
        ('nl',    'ISA',        'ISABEL'),
        ('nl',    'SEM',        'SANDER'),
        ('nl',    'TIM',        'TIMON'),
        ('pl',    'ALEKSANDER', 'ALEKS'),
        ('pl',    'FRANCISZEK', 'FRANEK'),
        ('pl',    'IGA',        'JAGODA'),
        ('pl',    'JAN',        'JANEK'),
        ('pl',    'KRZYSZTOF',  'KRZYS'),
        ('pt_BR', 'ANA',        'ANABELA'),
        ('pt_BR', 'MARGARIDA',  'MARGA'),
        ('pt_BR', 'RUI',        'RODRIGO'),
        ('pt_BR', 'VALENTINA',  'VALEN'),
        ('pt_PT', 'ANA',        'ANABELA'),
        ('pt_PT', 'MARGARIDA',  'MARGA'),
        ('pt_PT', 'RUI',        'RODRIGO'),
        ('pt_PT', 'VALENTINA',  'VALEN'),
        ('tr',    'ALI',        'ALICAN')
      ) AS m(lang, old_base, new_base)
     WHERE m.lang = v_b.language
       AND m.old_base = v_b.base;

    v_base := COALESCE(v_base, v_b.base);

    -- Ya cumple y no hay que cambiarle la base: se deja en paz.
    CONTINUE WHEN v_base = v_b.base AND v_b.display_name ~ v_ok_pattern;

    -- Sufijo nuevo hasta dar con un nombre libre. Dos jugadores SÍ pueden
    -- compartir base (para eso está el sufijo), pero el nombre completo es
    -- único en public_players.
    v_try  := 0;
    v_free := FALSE;
    WHILE NOT v_free AND v_try < 25 LOOP
      v_new := v_base || '-' || public.player_style_suffix();
      v_free := NOT EXISTS (
                  SELECT 1 FROM public.public_players p
                   WHERE p.display_name = v_new AND p.id IS DISTINCT FROM v_b.player_id
                ) AND NOT EXISTS (
                  SELECT 1 FROM public.bot_profiles b2
                   WHERE b2.display_name = v_new AND b2.id <> v_b.id
                );
      v_try := v_try + 1;
    END LOOP;

    CONTINUE WHEN NOT v_free;   -- no debería pasar (2 300 sufijos por base)

    UPDATE public.bot_profiles SET display_name = v_new WHERE id = v_b.id;

    -- El ghost enlazado (046) tiene que llamarse igual: es la misma persona.
    IF v_b.player_id IS NOT NULL THEN
      UPDATE public.public_players SET display_name = v_new WHERE id = v_b.player_id;
    END IF;

    n_renamed := n_renamed + 1;
  END LOOP;

  RETURN n_renamed;
END;
$$ LANGUAGE plpgsql SECURITY DEFINER SET search_path = public, pg_temp;

REVOKE EXECUTE ON FUNCTION public.fix_bot_roster_names() FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.fix_bot_roster_names() TO service_role;

SELECT public.fix_bot_roster_names();

-- ── Y que no vuelva a pasar ─────────────────────────────────────────────────
-- El CHECK se añade DESPUÉS del renombrado: si quedara una sola fila fuera de
-- la regla, este ALTER falla y la migración entera se deshace.
DO $$
BEGIN
  ALTER TABLE public.bot_profiles
    ADD CONSTRAINT bot_profiles_display_name_like_player
    CHECK (display_name ~ '^[A-Z][A-Z0-9]{3,7}-([0-9]{2}[A-HJ-NP-Z]|[0-9][A-HJ-NP-Z][0-9]|[A-HJ-NP-Z][0-9]{2})$');
EXCEPTION
  WHEN duplicate_object THEN NULL;
END $$;
