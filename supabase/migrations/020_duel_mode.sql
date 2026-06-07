-- ============================================================
-- 020_duel_mode.sql — Modo Duelo (reto asíncrono 1 contra 1)
-- ============================================================
-- Un jugador genera un tablero, lo juega y comparte un enlace. Su rival
-- abre el enlace y juega EXACTAMENTE el mismo tablero con el mismo límite
-- de tiempo. Gana quien hace más puntos.
--
-- NOTAS DE ESQUEMA:
--   - public_players tiene PK `id` (UUID) — NO `player_id`. Las FKs de
--     este módulo apuntan a public_players(id).
--   - El tablero COMPLETO se guarda en la fila del duelo (board_letters +
--     board_words). El rival NO ejecuta DFS: usa board_words para validar
--     y puntuar, garantizando puntuación idéntica para ambos.
--   - RLS activada SIN políticas de cliente: TODO acceso va por Edge
--     Functions con service_role (los usuarios free son anónimos, una RLS
--     basada en JWT no aplica para ellos).
-- ============================================================

-- ── Tablero + metadatos del duelo ──────────────────────────────────────────
create table if not exists public.duels (
  id                  uuid primary key default gen_random_uuid(),
  created_at          timestamptz not null default now(),
  expires_at          timestamptz not null default (now() + interval '7 days'),
  creator_id          uuid not null
                        references public.public_players(id) on delete cascade,
  language            text not null,
  board_letters       jsonb not null,   -- rejilla de letras serializada
  board_words         jsonb not null,   -- { "PALABRA": puntos, ... } palabras válidas
  time_limit_seconds  int  not null default 90,
  status              text not null default 'active'
                        check (status in ('active','completed','expired')),
  rematch_of          uuid references public.duels(id) on delete set null
);

-- ── Participantes (incluye al creador; soporta N para duelos grupales) ──────
create table if not exists public.duel_participants (
  id            uuid primary key default gen_random_uuid(),
  duel_id       uuid not null references public.duels(id) on delete cascade,
  player_id     uuid not null
                  references public.public_players(id) on delete cascade,
  is_creator    boolean not null default false,
  status        text not null default 'invited'
                  check (status in ('invited','playing','completed','declined')),
  score         int,
  words_found   jsonb,
  finished_at   timestamptz,
  created_at    timestamptz not null default now(),
  unique (duel_id, player_id)
);

-- ── Estadísticas agregadas de duelo por jugador ────────────────────────────
alter table public.public_players
  add column if not exists duel_wins        int not null default 0,
  add column if not exists duel_losses      int not null default 0,
  add column if not exists duel_draws       int not null default 0,
  add column if not exists duel_win_streak  int not null default 0,
  add column if not exists duel_best_streak int not null default 0,
  add column if not exists duels_created    int not null default 0;

-- ── Índices ────────────────────────────────────────────────────────────────
create index if not exists idx_duel_participants_player
  on public.duel_participants(player_id, status);
create index if not exists idx_duel_participants_duel
  on public.duel_participants(duel_id);
create index if not exists idx_duels_creator
  on public.duels(creator_id);
create index if not exists idx_duels_status_expires
  on public.duels(status, expires_at);

-- ── RLS — activada SIN políticas de cliente ────────────────────────────────
-- Todo acceso (lectura y escritura) va por Edge Functions con service_role,
-- que bypasean RLS. El cliente Flutter NUNCA hace select/insert directo
-- sobre estas tablas. Esto evita exponer datos a usuarios anónimos.
alter table public.duels             enable row level security;
alter table public.duel_participants enable row level security;

-- ── RPC: incrementar duels_created de forma atómica ────────────────────────
-- Mismo patrón que increment_player_scores (migración 011). Lo usa la Edge
-- Function create-duel.
create or replace function public.increment_duels_created(p_player_id uuid)
returns void
language sql
security definer
as $$
  update public.public_players
     set duels_created = duels_created + 1
   where id = p_player_id;
$$;

-- ── RPC: aplicar el resultado de un duelo a las stats del jugador ──────────
-- Lo usa submit-duel-score al resolver un duelo (todos los participantes
-- completados). Actualiza victorias/derrotas/empates y rachas de forma
-- atómica.
--   win  → duel_wins+1, duel_win_streak+1, duel_best_streak = max(...)
--   lose → duel_losses+1, duel_win_streak = 0
--   draw → duel_draws+1 (la racha no cambia)
create or replace function public.apply_duel_result(
  p_player_id uuid,
  p_result    text
)
returns void
language plpgsql
security definer
as $$
begin
  if p_result = 'win' then
    update public.public_players
       set duel_wins        = duel_wins + 1,
           duel_win_streak   = duel_win_streak + 1,
           duel_best_streak  = greatest(duel_best_streak, duel_win_streak + 1)
     where id = p_player_id;
  elsif p_result = 'lose' then
    update public.public_players
       set duel_losses      = duel_losses + 1,
           duel_win_streak   = 0
     where id = p_player_id;
  elsif p_result = 'draw' then
    update public.public_players
       set duel_draws        = duel_draws + 1
     where id = p_player_id;
  end if;
end;
$$;

-- ── Janitor: caducar duelos vencidos ───────────────────────────────────────
-- Llamada por la Edge Function `expire-duels` (programada vía GitHub Actions,
-- ya que pg_cron no está disponible en este tier de Supabase — mismo patrón
-- que close_expired_custom_leagues en la migración 016).
create or replace function public.expire_old_duels()
returns integer
language plpgsql
security definer
as $$
declare
  affected integer;
begin
  update public.duels
     set status = 'expired'
   where status = 'active'
     and expires_at < now();
  get diagnostics affected = row_count;
  return affected;
end;
$$;
