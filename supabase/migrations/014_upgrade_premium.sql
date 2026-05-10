-- ============================================================================
-- 014 — Edge Function y helpers para upgrade free → premium
-- ============================================================================

-- Función para vincular un public_player con una cuenta de Supabase Auth
-- Se llama desde la Edge Function link-premium-account
CREATE OR REPLACE FUNCTION link_player_to_auth(
  p_player_id    UUID,
  p_auth_user_id UUID,
  p_device_id    TEXT
)
RETURNS JSONB AS $$
DECLARE
  v_player RECORD;
BEGIN
  -- Verificar que el player existe y el device_id coincide
  SELECT * INTO v_player
  FROM public_players
  WHERE id = p_player_id AND device_id = p_device_id;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'error', 'player_not_found_or_device_mismatch');
  END IF;

  -- Verificar que este auth_user_id no está ya vinculado a otro player
  IF EXISTS (
    SELECT 1 FROM public_players
    WHERE auth_user_id = p_auth_user_id AND id != p_player_id
  ) THEN
    RETURN jsonb_build_object('ok', false, 'error', 'auth_already_linked');
  END IF;

  -- Actualizar public_players
  UPDATE public_players
  SET
    auth_user_id = p_auth_user_id,
    account_type = 'premium',
    device_id    = NULL          -- ya no se necesita device_id en premium
  WHERE id = p_player_id;

  RETURN jsonb_build_object('ok', true);
END;
$$ LANGUAGE plpgsql SECURITY DEFINER;
