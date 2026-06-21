-- ============================================================================
-- 026_consolidate_account_sync.sql
-- Consolidación del backup de datos premium.
--
-- El backup (profiles + user_achievements) va SIEMPRE ligado a la cuenta
-- autenticada (auth.uid). profiles ya tenía RLS correcto (migración 023:
-- auth.uid() = id). user_achievements tenía un RLS basado en
-- current_setting('app.player_id'), que el cliente Flutter NO puede setear, por
-- lo que el backup de logros nunca funcionaba. Aquí lo alineamos con profiles:
-- el propietario es la cuenta autenticada (user_id = auth.uid()).
--
-- Recordatorio del modelo:
--   · player_id (public_players.id) = identidad de juego (rankings/duelos).
--   · auth.uid                       = cuenta para backup de datos.
--   · premium                        = SOLO compra verificada de Google Play
--                                      (validate-google-play-receipt →
--                                       public_players.account_type).
-- ============================================================================

ALTER TABLE public.user_achievements ENABLE ROW LEVEL SECURITY;

-- Eliminar la política antigua basada en GUC (inalcanzable desde el cliente).
DROP POLICY IF EXISTS "Users can manage own achievements" ON public.user_achievements;
DROP POLICY IF EXISTS user_achievements_select_own ON public.user_achievements;
DROP POLICY IF EXISTS user_achievements_insert_own ON public.user_achievements;
DROP POLICY IF EXISTS user_achievements_update_own ON public.user_achievements;
DROP POLICY IF EXISTS user_achievements_delete_own ON public.user_achievements;

CREATE POLICY user_achievements_select_own
  ON public.user_achievements FOR SELECT
  TO authenticated
  USING ((SELECT auth.uid()) = user_id);

CREATE POLICY user_achievements_insert_own
  ON public.user_achievements FOR INSERT
  TO authenticated
  WITH CHECK ((SELECT auth.uid()) = user_id);

CREATE POLICY user_achievements_update_own
  ON public.user_achievements FOR UPDATE
  TO authenticated
  USING ((SELECT auth.uid()) = user_id)
  WITH CHECK ((SELECT auth.uid()) = user_id);

-- ----------------------------------------------------------------------------
-- public_players: tras la migración 018 solo el rol `anon` podía leer. Los
-- usuarios premium autenticados también necesitan leer su fila (restaurar
-- premium/identidad y ver rankings). public_players son datos de juego no
-- sensibles (ya legibles por todos vía anon), así que añadimos lectura para
-- `authenticated` con la misma semántica.
-- ----------------------------------------------------------------------------
DROP POLICY IF EXISTS public_players_select_authenticated ON public.public_players;
CREATE POLICY public_players_select_authenticated
  ON public.public_players FOR SELECT
  TO authenticated
  USING (true);
