-- ============================================================================
-- 041 — Reafirma el permiso de ejecución de db_janitor()
-- ----------------------------------------------------------------------------
-- El workflow "DB janitor (limpieza diaria)" fallaba con:
--   HTTP 401 — {"code":"42501","message":"permission denied for function db_janitor"}
--
-- 42501 = el rol con el que PostgREST ejecuta el RPC NO tiene EXECUTE. La
-- función solo lo concede a service_role (ver 031). El grant ya estaba escrito
-- en 031, pero por si no llegó a aplicarse en producción lo reafirmamos aquí.
-- GRANT/REVOKE son idempotentes, así que aplicar esto no rompe nada si ya estaba.
--
-- OJO — si tras aplicar esto el workflow SIGUE devolviendo 401/42501, la causa
-- NO es el grant sino la CLAVE del secret de GitHub SUPABASE_SERVICE_ROLE_KEY:
-- estaría caducada, rotada o sería la anon key (el 401, en vez de 403, apunta
-- justo a eso). Comprobación en el SQL Editor:
--   SELECT has_function_privilege('service_role','public.db_janitor()','EXECUTE');
-- Si devuelve true, el grant está bien y hay que actualizar el secret con la
-- service_role key actual (Supabase → Project Settings → API).
--
-- No hace falta conceder nada más: db_janitor() es SECURITY DEFINER, así que
-- borra de todas las tablas con los permisos de su dueño; el llamante solo
-- necesita EXECUTE sobre esta única función.
-- ============================================================================

REVOKE EXECUTE ON FUNCTION public.db_janitor() FROM PUBLIC, anon, authenticated;
GRANT  EXECUTE ON FUNCTION public.db_janitor() TO service_role;
