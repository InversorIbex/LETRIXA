-- ============================================================================
-- 052 — La limpieza de inactivos no borra cuentas vinculadas  (2026-10-09)
--
-- Promoción: quien se da de alta ANTES del 1-ene-2027 (hora de España) es
-- Premium gratis PARA SIEMPRE. La prueba es public_players.created_at, que pone
-- el servidor (ver supabase/functions/_shared/premium.ts).
--
-- Con la promo cualquiera puede vincular su cuenta (Google / email) para la
-- copia en la nube. Antes solo lo hacían los premium de pago, que la limpieza
-- ya respetaba por ser account_type 'premium'. Un free vinculado, en cambio,
-- se borraba tras p_days sin jugar y con él su Premium de por vida y su copia.
--
-- Ahora la limpieza se salta a quien tenga auth_user_id. Los perfiles anónimos
-- inactivos se siguen borrando, como dice la política de privacidad.
-- (Mismo cuerpo que la 046 + la condición nueva.)
-- ============================================================================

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
      AND  auth_user_id IS NULL
      AND  (last_played_at IS NULL OR last_played_at < NOW() - (p_days || ' days')::INTERVAL)
    RETURNING id
  )
  SELECT count(*) INTO affected FROM deleted;

  RETURN COALESCE(affected, 0);
END;
$$;
