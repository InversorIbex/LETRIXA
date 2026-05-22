-- ============================================================================
-- 019_room_total_rounds.sql
-- Adds configurable rounds (1-5) per multiplayer room.
-- Default 5 preserves the previous hardcoded GameConfig.maxRounds behaviour
-- for any room that doesn't set it explicitly.
-- ============================================================================

ALTER TABLE public.game_rooms
    ADD COLUMN IF NOT EXISTS total_rounds INT NOT NULL DEFAULT 5;

-- Bound the value at the DB level so the client can't sneak in invalid rounds.
ALTER TABLE public.game_rooms
    DROP CONSTRAINT IF EXISTS game_rooms_total_rounds_check;

ALTER TABLE public.game_rooms
    ADD CONSTRAINT game_rooms_total_rounds_check
    CHECK (total_rounds BETWEEN 1 AND 5);
