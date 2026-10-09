-- ============================================================================
-- 050 — Vincular cuenta (Google / email) YA NO concede premium  (2026-10-09)
--
-- CONTEXTO: hasta el 31-dic-2026 todo el mundo tiene las ventajas premium
-- gratis (promoción "Publicidad eliminada"). Eso abre a TODOS el botón de
-- "Vincular cuenta" para la copia en la nube, que antes solo veía quien había
-- pagado.
--
-- BUG que destapa: `link_player_to_auth` (014) seguía haciendo
--     account_type = 'premium', device_id = NULL
-- al vincular. El comentario de link-premium-account dice que vincular NO
-- concede premium, pero la función SQL sí lo hacía. Con la promo, cualquiera
-- que vinculase cuenta se quedaba premium PARA SIEMPRE (también después del
-- 31-dic) y, peor, con device_id NULL y account_type 'premium' las Edge
-- Functions dejan de exigirle prueba de posesión del dispositivo.
--
-- AHORA:
--   · Vincular solo escribe auth_user_id. account_type y device_id no se tocan:
--     premium sigue siendo SOLO la compra verificada de Google Play.
--   · Si la cuenta YA estaba vinculada a ese jugador (reinstalación o móvil
--     nuevo), el JWT prueba la propiedad y re-atamos el jugador free al
--     dispositivo actual. Sin esto, un free que restaura en otro móvil adopta
--     su player_id pero las Edge Functions le rechazan con device_id_invalido
--     porque en BD sigue el device_id del móvil viejo.
--   · Al re-atar, el jugador "de usar y tirar" que el móvil nuevo creó al
--     arrancar (mismo device_id, sin cuenta) suelta ese device_id para que
--     register-free-player no encuentre DOS filas para el mismo dispositivo.
--     No se borra (puede tener partidas); la limpieza de inactivos se lo lleva.
--   · Los premium de pago (device_id NULL, dispositivos en premium_devices)
--     pueden vincular desde un dispositivo registrado, igual que en
--     delete_account (042).
-- ============================================================================

CREATE OR REPLACE FUNCTION public.link_player_to_auth(
  p_player_id    UUID,
  p_auth_user_id UUID,
  p_device_id    TEXT
)
RETURNS JSONB
LANGUAGE plpgsql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
DECLARE
  v_player RECORD;
BEGIN
  IF p_player_id IS NULL OR p_auth_user_id IS NULL
     OR p_device_id IS NULL OR p_device_id = '' THEN
    RETURN jsonb_build_object('ok', false, 'error', 'missing_params');
  END IF;

  SELECT id, account_type, device_id, auth_user_id INTO v_player
  FROM public.public_players
  WHERE id = p_player_id
  FOR UPDATE;

  IF NOT FOUND THEN
    RETURN jsonb_build_object('ok', false, 'error', 'player_not_found_or_device_mismatch');
  END IF;

  -- ── Ya vinculada a esta cuenta: re-atar al dispositivo actual ────────────
  IF v_player.auth_user_id = p_auth_user_id THEN
    IF v_player.account_type = 'free'
       AND v_player.device_id IS DISTINCT FROM p_device_id THEN
      UPDATE public.public_players
      SET    device_id = 'released:' || gen_random_uuid()::text
      WHERE  device_id = p_device_id
        AND  id <> p_player_id
        AND  auth_user_id IS NULL
        AND  account_type = 'free'
        AND  NOT COALESCE(is_synthetic, false);

      UPDATE public.public_players
      SET    device_id = p_device_id
      WHERE  id = p_player_id;
    END IF;
    RETURN jsonb_build_object('ok', true, 'relinked', true);
  END IF;

  -- ── Primera vinculación: exigir posesión del dispositivo ─────────────────
  IF NOT (
       v_player.device_id = p_device_id
    OR EXISTS (
         SELECT 1 FROM public.premium_devices pd
         WHERE  pd.player_id = p_player_id AND pd.device_id = p_device_id
       )
  ) THEN
    RETURN jsonb_build_object('ok', false, 'error', 'player_not_found_or_device_mismatch');
  END IF;

  IF v_player.auth_user_id IS NOT NULL THEN
    -- Este jugador ya pertenece a OTRA cuenta.
    RETURN jsonb_build_object('ok', false, 'error', 'player_already_linked');
  END IF;

  IF EXISTS (
    SELECT 1 FROM public.public_players
    WHERE auth_user_id = p_auth_user_id AND id <> p_player_id
  ) THEN
    RETURN jsonb_build_object('ok', false, 'error', 'auth_already_linked');
  END IF;

  UPDATE public.public_players
  SET    auth_user_id = p_auth_user_id
  WHERE  id = p_player_id;

  RETURN jsonb_build_object('ok', true, 'relinked', false);
END;
$$;

REVOKE ALL ON FUNCTION public.link_player_to_auth(uuid, uuid, text) FROM PUBLIC;
REVOKE ALL ON FUNCTION public.link_player_to_auth(uuid, uuid, text) FROM anon, authenticated;
GRANT EXECUTE ON FUNCTION public.link_player_to_auth(uuid, uuid, text) TO service_role;
