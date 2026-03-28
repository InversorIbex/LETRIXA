-- Migration 005: Fix language CHECK constraint to support all 7 app languages
-- Previous constraint in 004 only accepted 'es', 'en', 'fr' — causing failures
-- when creating rooms in German, Portuguese, or locale-specific English codes.

ALTER TABLE game_rooms
  DROP CONSTRAINT IF EXISTS game_rooms_language_check;

ALTER TABLE game_rooms
  ADD CONSTRAINT game_rooms_language_check
  CHECK (language IN ('es', 'en', 'en_US', 'en_GB', 'fr', 'de', 'pt_BR', 'pt_PT'));
