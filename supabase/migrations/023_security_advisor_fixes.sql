-- ============================================================================
-- 023 — Fixes del Supabase Security Advisor / Performance Advisor (2026-05-27)
--
-- Resuelve:
--   • 3 CRITICAL   — RLS disabled en seasons; views ranking_global y
--                    ranking_daily_challenge en SECURITY DEFINER.
--   • 3 WARNING    — Auth RLS init plan (auth.uid() sin envolver en SELECT)
--                    en profiles, custom_leagues y custom_league_members.
--   • 2 WARNING    — Multiple permissive policies en profiles (SELECT y UPDATE).
--                    Se elimina además "Profiles are viewable by everyone" que
--                    filtraba premium_transaction_id e is_premium a anon.
--   • 24 WARNING   — Function search_path mutable: SET search_path en cada
--                    función propia del proyecto.
-- ============================================================================

-- ============================================================================
-- 1) RLS en seasons
-- La migración 012 lo hacía, pero la 013 dropea y recrea la tabla y olvidó
-- volver a habilitar RLS. Las temporadas son públicas (lectura), service_role
-- mantiene control total para close_season_manually().
-- ============================================================================
ALTER TABLE public.seasons ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS "Anyone can read seasons"    ON public.seasons;
DROP POLICY IF EXISTS "Service role manages seasons" ON public.seasons;
DROP POLICY IF EXISTS seasons_select_all           ON public.seasons;
DROP POLICY IF EXISTS seasons_service_all          ON public.seasons;

CREATE POLICY seasons_select_all
  ON public.seasons FOR SELECT
  TO anon, authenticated
  USING (true);

CREATE POLICY seasons_service_all
  ON public.seasons FOR ALL
  TO service_role
  USING (true)
  WITH CHECK (true);

-- ============================================================================
-- 2) Views en SECURITY INVOKER
-- En Postgres 15+ las views son SECURITY DEFINER por defecto (heredan el rol
-- creador). Forzamos invoker para que respeten RLS del usuario que consulta.
-- Las tablas base (public_players, daily_scores) ya tienen policies de SELECT
-- públicas (migraciones 009 y 018), así que la app sigue leyendo igual.
-- ============================================================================
ALTER VIEW public.ranking_global          SET (security_invoker = true);
ALTER VIEW public.ranking_daily_challenge SET (security_invoker = true);

-- ============================================================================
-- 3) Policies de profiles — reescritura completa
--
-- Estado previo (visto en pg_policies):
--   - "Profiles are viewable by everyone"  SELECT  USING (true)            ← FUGA: anyone podía leer premium_transaction_id, is_premium
--   - "Users can update their own profile" UPDATE  USING (auth.uid()=id)   ← auth.uid() sin envolver
--   - "Users can read own profile"         SELECT  USING (current_setting(app.player_id)=id)  ← vestigial
--   - "Users can update own profile"       UPDATE  USING (current_setting(app.player_id)=id)  ← vestigial
--   - "Users can insert own profile"       INSERT  WITH CHECK (current_setting(app.player_id)=id)
--
-- La app cliente sólo lee/escribe el PROPIO profile (.eq('id', user.id) en
-- sync_service.dart y upgrade_service.dart). Por tanto:
--   - SELECT, UPDATE, INSERT restringidos al dueño con (select auth.uid()).
--   - Se elimina la lectura pública (filtraba datos premium).
-- ============================================================================
DROP POLICY IF EXISTS "Profiles are viewable by everyone"   ON public.profiles;
DROP POLICY IF EXISTS "Users can update their own profile"  ON public.profiles;
DROP POLICY IF EXISTS "Users can read own profile"          ON public.profiles;
DROP POLICY IF EXISTS "Users can update own profile"        ON public.profiles;
DROP POLICY IF EXISTS "Users can insert own profile"        ON public.profiles;
DROP POLICY IF EXISTS profiles_select_own                   ON public.profiles;
DROP POLICY IF EXISTS profiles_update_own                   ON public.profiles;
DROP POLICY IF EXISTS profiles_insert_own                   ON public.profiles;

CREATE POLICY profiles_select_own
  ON public.profiles FOR SELECT
  TO authenticated
  USING ((SELECT auth.uid()) = id);

CREATE POLICY profiles_update_own
  ON public.profiles FOR UPDATE
  TO authenticated
  USING ((SELECT auth.uid()) = id)
  WITH CHECK ((SELECT auth.uid()) = id);

CREATE POLICY profiles_insert_own
  ON public.profiles FOR INSERT
  TO authenticated
  WITH CHECK ((SELECT auth.uid()) = id);

-- ============================================================================
-- 4) Policies de custom_leagues / custom_league_members
-- Envolver auth.uid() en (SELECT auth.uid()) para evitar re-evaluación por
-- fila. Misma semántica.
-- ============================================================================
DROP POLICY IF EXISTS "custom_leagues_delete_creator_or_service" ON public.custom_leagues;
CREATE POLICY "custom_leagues_delete_creator_or_service"
  ON public.custom_leagues FOR DELETE
  USING (
    (SELECT auth.role()) = 'service_role'
    OR creator_id IN (
      SELECT id FROM public.public_players WHERE auth_user_id = (SELECT auth.uid())
    )
  );

DROP POLICY IF EXISTS "custom_league_members_delete_self_or_service" ON public.custom_league_members;
CREATE POLICY "custom_league_members_delete_self_or_service"
  ON public.custom_league_members FOR DELETE
  USING (
    (SELECT auth.role()) = 'service_role'
    OR player_id IN (
      SELECT id FROM public.public_players WHERE auth_user_id = (SELECT auth.uid())
    )
  );

-- ============================================================================
-- 5) Function search_path mutable
-- Fijamos search_path = public, pg_temp en todas las funciones propias.
-- Esto impide que un objeto malicioso en un esquema atacante sea resuelto en
-- su lugar. Ninguna de estas funciones referencia el esquema auth.* desde
-- nombres no calificados, así que es seguro omitir 'auth' del search_path.
-- ============================================================================
ALTER FUNCTION public.activate_premium(uuid, text)                              SET search_path = public, pg_temp;
ALTER FUNCTION public.add_score_to_active_custom_leagues(uuid, integer)         SET search_path = public, pg_temp;
ALTER FUNCTION public.apply_duel_result(uuid, text)                             SET search_path = public, pg_temp;
ALTER FUNCTION public.cleanup_inactive_free_players(integer)                    SET search_path = public, pg_temp;
ALTER FUNCTION public.cleanup_old_game_rooms(integer)                           SET search_path = public, pg_temp;
ALTER FUNCTION public.cleanup_old_multiplayer_data()                            SET search_path = public, pg_temp;
ALTER FUNCTION public.cleanup_old_rate_limits()                                 SET search_path = public, pg_temp;
ALTER FUNCTION public.cleanup_old_rooms()                                       SET search_path = public, pg_temp;
ALTER FUNCTION public.close_custom_league(text)                                 SET search_path = public, pg_temp;
ALTER FUNCTION public.close_expired_custom_leagues()                            SET search_path = public, pg_temp;
ALTER FUNCTION public.close_season_manually()                                   SET search_path = public, pg_temp;
ALTER FUNCTION public.enforce_room_capacity()                                   SET search_path = public, pg_temp;
ALTER FUNCTION public.expire_old_duels()                                        SET search_path = public, pg_temp;
ALTER FUNCTION public.get_league_for_score(bigint)                              SET search_path = public, pg_temp;
ALTER FUNCTION public.handle_new_auth_user()                                    SET search_path = public, pg_temp;
ALTER FUNCTION public.increment_duels_created(uuid)                             SET search_path = public, pg_temp;
ALTER FUNCTION public.increment_game_count(text, date)                          SET search_path = public, pg_temp;
ALTER FUNCTION public.increment_player_scores(uuid, bigint)                     SET search_path = public, pg_temp;
ALTER FUNCTION public.link_player_to_auth(uuid, uuid, text)                     SET search_path = public, pg_temp;
ALTER FUNCTION public.purge_old_expired_duels(integer)                          SET search_path = public, pg_temp;
ALTER FUNCTION public.sync_player_league()                                      SET search_path = public, pg_temp;
ALTER FUNCTION public.update_player_stats()                                     SET search_path = public, pg_temp;
ALTER FUNCTION public.update_updated_at()                                       SET search_path = public, pg_temp;
ALTER FUNCTION public.update_updated_at_column()                                SET search_path = public, pg_temp;
