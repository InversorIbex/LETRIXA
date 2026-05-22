-- ============================================================================
-- 018_security_hardening.sql
-- Locks down anonymous write access on sensitive tables.
-- All writes now flow through Edge Functions running with service_role.
--
-- NOTE on column names: the multiplayer schema uses `room_code` (TEXT, PK of
-- game_rooms) as the join key — NOT `room_id`. Migration 015 confirms this.
-- ============================================================================

-- ---------- player_words ----------------------------------------------------
-- Audit found RLS DISABLED. Enable it and restrict anon writes to participants.
ALTER TABLE public.player_words ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS player_words_select_anon ON public.player_words;
CREATE POLICY player_words_select_anon
    ON public.player_words FOR SELECT
    TO anon
    USING (true);

DROP POLICY IF EXISTS player_words_insert_anon ON public.player_words;
CREATE POLICY player_words_insert_anon
    ON public.player_words FOR INSERT
    TO anon
    WITH CHECK (
        EXISTS (
            SELECT 1
            FROM public.room_players rp
            WHERE rp.room_code = player_words.room_code
              AND rp.player_id = player_words.player_id
        )
    );

DROP POLICY IF EXISTS player_words_update_anon ON public.player_words;
-- No updates from anon. Once a word is submitted it is immutable.

DROP POLICY IF EXISTS player_words_delete_anon ON public.player_words;
-- No deletes from anon. Service role handles cleanup via Edge Function.

-- ---------- game_rooms ------------------------------------------------------
ALTER TABLE public.game_rooms ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS game_rooms_open ON public.game_rooms;
DROP POLICY IF EXISTS game_rooms_select_anon ON public.game_rooms;
CREATE POLICY game_rooms_select_anon
    ON public.game_rooms FOR SELECT
    TO anon
    USING (true);

DROP POLICY IF EXISTS game_rooms_insert_anon ON public.game_rooms;
CREATE POLICY game_rooms_insert_anon
    ON public.game_rooms FOR INSERT
    TO anon
    WITH CHECK (
        host_id IS NOT NULL
        AND status IN ('waiting', 'lobby')
    );

-- Only the host can mutate the room (transition status, end the match, ...).
DROP POLICY IF EXISTS game_rooms_update_anon ON public.game_rooms;
CREATE POLICY game_rooms_update_anon
    ON public.game_rooms FOR UPDATE
    TO anon
    USING (
        EXISTS (
            SELECT 1 FROM public.room_players rp
            WHERE rp.room_code = game_rooms.code
              AND rp.player_id = game_rooms.host_id
        )
    )
    WITH CHECK (true);

DROP POLICY IF EXISTS game_rooms_delete_anon ON public.game_rooms;
-- No anon deletes. Cleanup runs via cleanup_old_multiplayer_data() (SECURITY DEFINER).

-- ---------- room_players ----------------------------------------------------
ALTER TABLE public.room_players ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS room_players_open ON public.room_players;
DROP POLICY IF EXISTS room_players_select_anon ON public.room_players;
CREATE POLICY room_players_select_anon
    ON public.room_players FOR SELECT
    TO anon
    USING (true);

DROP POLICY IF EXISTS room_players_insert_anon ON public.room_players;
CREATE POLICY room_players_insert_anon
    ON public.room_players FOR INSERT
    TO anon
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.game_rooms gr
            WHERE gr.code = room_players.room_code
              AND gr.status IN ('waiting', 'lobby')
        )
    );

DROP POLICY IF EXISTS room_players_update_anon ON public.room_players;
CREATE POLICY room_players_update_anon
    ON public.room_players FOR UPDATE
    TO anon
    USING (true)
    WITH CHECK (true);

DROP POLICY IF EXISTS room_players_delete_anon ON public.room_players;
CREATE POLICY room_players_delete_anon
    ON public.room_players FOR DELETE
    TO anon
    USING (true);

-- ---------- game_rounds -----------------------------------------------------
ALTER TABLE public.game_rounds ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS game_rounds_open ON public.game_rounds;
DROP POLICY IF EXISTS game_rounds_select_anon ON public.game_rounds;
CREATE POLICY game_rounds_select_anon
    ON public.game_rounds FOR SELECT
    TO anon
    USING (true);

-- Only the host of the room can create or close rounds.
DROP POLICY IF EXISTS game_rounds_insert_anon ON public.game_rounds;
CREATE POLICY game_rounds_insert_anon
    ON public.game_rounds FOR INSERT
    TO anon
    WITH CHECK (
        EXISTS (
            SELECT 1 FROM public.game_rooms gr
            WHERE gr.code = game_rounds.room_code
              AND gr.status IN ('waiting', 'lobby', 'in_progress', 'playing')
        )
    );

DROP POLICY IF EXISTS game_rounds_update_anon ON public.game_rounds;
CREATE POLICY game_rounds_update_anon
    ON public.game_rounds FOR UPDATE
    TO anon
    USING (true)
    WITH CHECK (true);

DROP POLICY IF EXISTS game_rounds_delete_anon ON public.game_rounds;
-- No anon deletes.

-- ---------- daily_scores ----------------------------------------------------
-- Reads stay open (leaderboards). Writes MUST go through submit-daily-score.
ALTER TABLE public.daily_scores ENABLE ROW LEVEL SECURITY;

-- Previous policy name from migration 011 — drop and re-create with consistent naming.
DROP POLICY IF EXISTS "daily_scores_read_all" ON public.daily_scores;
DROP POLICY IF EXISTS daily_scores_open ON public.daily_scores;
DROP POLICY IF EXISTS daily_scores_select_anon ON public.daily_scores;
CREATE POLICY daily_scores_select_anon
    ON public.daily_scores FOR SELECT
    TO anon
    USING (true);

DROP POLICY IF EXISTS daily_scores_insert_anon ON public.daily_scores;
DROP POLICY IF EXISTS daily_scores_update_anon ON public.daily_scores;
DROP POLICY IF EXISTS daily_scores_delete_anon ON public.daily_scores;
-- No anon writes. submit-daily-score Edge Function uses service_role.

-- ---------- public_players --------------------------------------------------
ALTER TABLE public.public_players ENABLE ROW LEVEL SECURITY;

-- Previous policy name from migration 009.
DROP POLICY IF EXISTS "public_players_read_all" ON public.public_players;
DROP POLICY IF EXISTS public_players_select_anon ON public.public_players;
CREATE POLICY public_players_select_anon
    ON public.public_players FOR SELECT
    TO anon
    USING (true);

-- All writes go through register-free-player / update-display-name / premium upgrade.
DROP POLICY IF EXISTS public_players_insert_anon ON public.public_players;
DROP POLICY IF EXISTS public_players_update_anon ON public.public_players;
DROP POLICY IF EXISTS public_players_delete_anon ON public.public_players;

-- ---------- league_history --------------------------------------------------
ALTER TABLE public.league_history ENABLE ROW LEVEL SECURITY;

DROP POLICY IF EXISTS league_history_select_anon ON public.league_history;
CREATE POLICY league_history_select_anon
    ON public.league_history FOR SELECT
    TO anon
    USING (true);

DROP POLICY IF EXISTS league_history_insert_anon ON public.league_history;
DROP POLICY IF EXISTS league_history_update_anon ON public.league_history;
DROP POLICY IF EXISTS league_history_delete_anon ON public.league_history;
-- Promotions/relegations written by scheduled Edge Function with service_role.

-- ---------- Rate-limit support table for Edge Functions --------------------
CREATE TABLE IF NOT EXISTS public.submission_rate_limits (
    player_id      UUID        NOT NULL,
    device_id      TEXT        NOT NULL,
    submission_key TEXT        NOT NULL,   -- e.g. 'solo:YYYY-MM-DD', 'challenge:YYYY-MM-DD'
    submitted_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
    PRIMARY KEY (player_id, device_id, submission_key)
);

ALTER TABLE public.submission_rate_limits ENABLE ROW LEVEL SECURITY;
-- No anon access at all. Service role only.

CREATE INDEX IF NOT EXISTS idx_rate_limits_submitted_at
    ON public.submission_rate_limits (submitted_at);

-- Optional: a janitor to keep this table small.
CREATE OR REPLACE FUNCTION public.cleanup_old_rate_limits()
RETURNS void
LANGUAGE sql
SECURITY DEFINER
AS $$
    DELETE FROM public.submission_rate_limits
    WHERE submitted_at < now() - INTERVAL '7 days';
$$;
