-- ============================================================================
-- 029_lock_device_id_and_registration_ratelimit.sql  (2026-06-24)
--
-- HALLAZGO ALTO (auditoría seguridad): `public_players` tenía RLS
-- `SELECT USING(true)` para anon y los grants por defecto de Supabase dan
-- SELECT sobre TODAS las columnas. Como RLS NO filtra columnas, cualquiera con
-- la anon key (extraíble del APK) podía volcar `device_id` y `auth_user_id` de
-- todos los jugadores:
--     GET /rest/v1/public_players?select=device_id,auth_user_id
-- `device_id` es la ÚNICA credencial que comprueban las Edge Functions, así que
-- con él un atacante podía:
--   • borrar/secuestrar cuentas (register-free-player force_new),
--   • enviar/inflar puntuaciones en nombre de otra persona (submit-daily-score).
--
-- FIX: un REVOKE de columna NO anula un GRANT de tabla en Postgres, así que hay
-- que quitar el SELECT a nivel de tabla y re-conceder SOLO las columnas
-- públicas seguras. device_id deja de ser legible por anon y authenticated;
-- auth_user_id se conserva para `authenticated` (lo usa
-- upgrade_service.restoreFromCloud filtrando por auth_user_id).
--
-- OJO mantenimiento: al re-conceder columnas explícitas, las columnas NUEVAS
-- que se añadan a public_players NO serán legibles por anon/authenticated hasta
-- que se incluyan aquí (seguro por defecto, pero hay que recordarlo).
--
-- Las Edge Functions usan service_role (bypassa RLS y grants) → no se ven
-- afectadas. La vista ranking_global solo expone columnas seguras.
-- ============================================================================

-- ---------- anon: solo columnas públicas (sin device_id ni auth_user_id) ----
REVOKE SELECT ON public.public_players FROM anon;
GRANT SELECT (
    id,
    display_name,
    account_type,
    language,
    last_played_at,
    global_score,
    season_score,
    current_league,
    created_at
) ON public.public_players TO anon;

-- ---------- authenticated: igual + auth_user_id (lo necesita el restore) -----
REVOKE SELECT ON public.public_players FROM authenticated;
GRANT SELECT (
    id,
    display_name,
    account_type,
    auth_user_id,
    language,
    last_played_at,
    global_score,
    season_score,
    current_league,
    created_at
) ON public.public_players TO authenticated;

-- ============================================================================
-- Rate-limit de registro (anti-spam de cuentas).
-- register-free-player no tenía límite: se podían crear miles de cuentas
-- falsas. Limitamos por IP (hash) las CREACIONES nuevas. La recuperación de un
-- registro existente por device_id no cuenta. NAT de operadora puede compartir
-- IP, por eso el límite es generoso (20/h) — frena el abuso masivo sin bloquear
-- a usuarios legítimos.
-- ============================================================================
CREATE TABLE IF NOT EXISTS public.registration_attempts (
    id          BIGSERIAL   PRIMARY KEY,
    ip_hash     TEXT        NOT NULL,
    created_at  TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX IF NOT EXISTS idx_reg_attempts_ip_time
    ON public.registration_attempts (ip_hash, created_at);

ALTER TABLE public.registration_attempts ENABLE ROW LEVEL SECURITY;
-- Sin policies para anon/authenticated → solo accesible por service_role.

-- Janitor para mantener la tabla pequeña.
CREATE OR REPLACE FUNCTION public.cleanup_old_registration_attempts()
RETURNS void
LANGUAGE sql
SECURITY DEFINER
SET search_path = public, pg_temp
AS $$
    DELETE FROM public.registration_attempts
    WHERE created_at < now() - INTERVAL '1 day';
$$;
