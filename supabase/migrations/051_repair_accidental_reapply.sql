-- ============================================================================
-- 051 — Reparación tras reaplicar por error las migraciones 005-011  (2026-10-09)
--
-- Un `supabase db push` con el historial remoto vacío volvió a ejecutar las
-- migraciones antiguas contra producción (la 012 falló y se deshizo sola, pero
-- 005-011 quedaron aplicadas). Eso devolvió objetos a su estado de entonces:
--
--   · 005  → CHECK de game_rooms.language SIN it/nl/id/tr/pl: crear salas en
--            italiano, neerlandés, indonesio, turco o polaco fallaba.  (028)
--   · 006/007/008/010/011 → CREATE OR REPLACE de funciones: se pierde el
--            `SET search_path` que puso la 023 (avisos del Security Advisor).
--   · 006/009/011 → vuelven políticas que 018/023/026 habían quitado.
--   · 010  → reaparece cleanup_inactive_free_players() SIN argumentos, versión
--            vieja que no protege a los ghosts (046).
--
-- Todo es idempotente: si alguna de esas migraciones no llegó a correr, esto no
-- cambia nada.
-- ============================================================================

-- ── 1. Idiomas de las salas (igual que 028) ─────────────────────────────────
ALTER TABLE public.game_rooms
  DROP CONSTRAINT IF EXISTS game_rooms_language_check;

ALTER TABLE public.game_rooms
  ADD CONSTRAINT game_rooms_language_check
  CHECK (language IN (
    'es',
    'en', 'en_US', 'en_GB',
    'fr',
    'de',
    'it',
    'pt_BR', 'pt_PT',
    'nl',
    'id',
    'tr',
    'pl'
  ));

-- ── 2. Políticas que ya se habían retirado (018, 023, 026) ──────────────────
DROP POLICY IF EXISTS "public_players_read_all"           ON public.public_players;
DROP POLICY IF EXISTS "daily_scores_read_all"             ON public.daily_scores;
DROP POLICY IF EXISTS "Users can read own profile"        ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile"      ON public.profiles;
DROP POLICY IF EXISTS "Users can insert own profile"      ON public.profiles;
DROP POLICY IF EXISTS "Users can manage own achievements" ON public.user_achievements;

-- ── 3. Versión vieja del limpiador de inactivos ─────────────────────────────
-- La buena es cleanup_inactive_free_players(p_days INT) de la 046 (respeta a
-- los ghosts); el workflow la llama con {"p_days": 100}.
DROP FUNCTION IF EXISTS public.cleanup_inactive_free_players();

-- ── 4. search_path fijo (023) en las funciones reescritas ───────────────────
DO $$
DECLARE
  f TEXT;
BEGIN
  FOREACH f IN ARRAY ARRAY[
    'public.cleanup_old_multiplayer_data()',
    'public.increment_game_count(text, date)',
    'public.handle_new_auth_user()',
    'public.activate_premium(uuid, text)',
    'public.update_updated_at()',
    'public.increment_player_scores(uuid, bigint)'
  ] LOOP
    IF to_regprocedure(f) IS NOT NULL THEN
      EXECUTE format('ALTER FUNCTION %s SET search_path = public, pg_temp', f);
    END IF;
  END LOOP;
END;
$$;
