-- ============================================================
-- 021_duel_ttl_and_purge.sql — Reduce TTL del duelo a 6 días
-- y añade purga física de duelos expired antiguos.
-- ============================================================
-- Política acordada con el usuario:
--   - Los duelos que no se juegan en 6 días pasan a 'expired'
--     (mismo flujo que ya existía con expire_old_duels, sólo
--     cambia el default de 7 → 6 días).
--   - Los duelos en estado 'expired' con más de 90 días desde
--     expires_at se borran físicamente. Los 'completed' nunca
--     se borran: forman el historial H2H, palabras escapadas,
--     revanchas, etc.
--   - El ON DELETE CASCADE de duel_participants se encarga de
--     los hijos. No se purga directamente esa tabla.
-- ============================================================

-- ── 1. TTL: 7 días → 6 días (solo afecta a INSERT futuros) ─────────────
alter table public.duels
  alter column expires_at
  set default (now() + interval '6 days');

-- ── 2. Purga física de expired antiguos ────────────────────────────────
-- p_grace_days = días desde expires_at antes de eliminar definitivamente.
-- Devuelve cuántas filas se borraron, para logging desde la Edge Function.
create or replace function public.purge_old_expired_duels(
  p_grace_days integer default 90
)
returns integer
language plpgsql
security definer
as $$
declare
  affected integer;
begin
  delete from public.duels
   where status = 'expired'
     and expires_at < now() - make_interval(days => p_grace_days);
  get diagnostics affected = row_count;
  return affected;
end;
$$;
