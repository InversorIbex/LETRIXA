-- ============================================================================
-- 042 — Borrado de cuenta y datos (RGPD art. 17 + política de cuentas de Google
--        Play, obligatoria desde 2024: ruta in-app + URL web de borrado).
-- ----------------------------------------------------------------------------
-- `public_players` es la tabla canónica del jugador. La INMENSA MAYORÍA de los
-- datos personales cuelgan de ella con ON DELETE CASCADE y se borran solos al
-- eliminar la fila (verificado sobre las migraciones 009–041):
--   duels(creator_id), duel_participants(player_id), matches(player_a/player_b),
--   matchmaking_queue, friendships(player_a/player_b), friend_invites(inviter),
--   game_invites(from/to_player), daily_scores, league_history,
--   custom_leagues(creator_id), custom_league_members, custom_league_history.
--
-- Sólo estas tablas NO tienen FK con cascada y se limpian a mano:
--   daily_game_counts(player_id TEXT), player_words(player_id TEXT),
--   submission_rate_limits(player_id UUID), premium_devices(player_id/device_id).
--
-- El usuario de auth.users (identidad Google/email de premium) NO se borra aquí:
-- se devuelve su id para que la Edge Function lo elimine con la API de admin.
-- (auth_user_id en public_players es ON DELETE SET NULL, así que borrar la fila
-- del jugador nunca arrastra por sí solo la cuenta de auth.)
--
-- Verificación de propiedad: se exige que el device_id coincida con el del
-- jugador (usuarios free) o que exista en premium_devices para ese jugador
-- (usuarios premium, cuyo device_id en public_players es NULL). Es la misma
-- credencial (device_id) que ya usan el resto de Edge Functions.
-- ============================================================================

CREATE OR REPLACE FUNCTION public.delete_account(
  p_player_id UUID,
  p_device_id TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_player       RECORD;
  v_auth_user_id UUID;
BEGIN
  IF p_player_id IS NULL OR p_device_id IS NULL OR length(trim(p_device_id)) = 0 THEN
    RETURN jsonb_build_object('ok', false, 'error', 'missing_params');
  END IF;

  -- Localizar y verificar propiedad de la cuenta.
  SELECT * INTO v_player
  FROM public.public_players
  WHERE id = p_player_id
    AND (
      device_id = p_device_id
      OR EXISTS (
        SELECT 1 FROM public.premium_devices pd
        WHERE pd.player_id = p_player_id AND pd.device_id = p_device_id
      )
    );

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'error', 'player_not_found_or_device_mismatch');
  END IF;

  v_auth_user_id := v_player.auth_user_id;

  -- --- Tablas sin cascada: limpieza explícita -------------------------------
  DELETE FROM public.daily_game_counts     WHERE player_id = p_player_id::text;
  DELETE FROM public.player_words          WHERE player_id = p_player_id::text;
  DELETE FROM public.submission_rate_limits WHERE player_id = p_player_id;
  DELETE FROM public.premium_devices       WHERE player_id = p_player_id
                                              OR device_id = p_device_id;

  -- --- Fila del jugador: ON DELETE CASCADE limpia todo lo demás --------------
  DELETE FROM public.public_players WHERE id = p_player_id;

  RETURN jsonb_build_object(
    'ok', true,
    'auth_user_id', v_auth_user_id  -- NULL si era una cuenta free
  );
END;
$$;

-- Sólo la Edge Function (service_role) puede invocarla. Nunca anon/authenticated.
REVOKE ALL ON FUNCTION public.delete_account(UUID, TEXT) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.delete_account(UUID, TEXT) FROM anon;
REVOKE ALL ON FUNCTION public.delete_account(UUID, TEXT) FROM authenticated;
GRANT EXECUTE ON FUNCTION public.delete_account(UUID, TEXT) TO service_role;
