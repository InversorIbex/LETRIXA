-- Migration 015: Create player_words table for multiplayer word persistence
-- This table stores words found by each player per round, enabling cross-device stats

CREATE TABLE IF NOT EXISTS public.player_words (
  id BIGSERIAL PRIMARY KEY,
  room_code TEXT NOT NULL REFERENCES public.game_rooms(code) ON DELETE CASCADE,
  round_number INT NOT NULL,
  player_id TEXT NOT NULL,
  word TEXT NOT NULL,
  found_at TIMESTAMPTZ NOT NULL DEFAULT NOW(),
  CONSTRAINT player_words_unique UNIQUE (room_code, round_number, player_id, word)
);

-- Index for fast lookup by room + round
CREATE INDEX IF NOT EXISTS idx_player_words_room_round
  ON public.player_words (room_code, round_number);

-- Index for fast lookup by player
CREATE INDEX IF NOT EXISTS idx_player_words_player
  ON public.player_words (player_id);

-- RLS: desactivado (usamos player_id de texto anónimo, sin auth JWT)
ALTER TABLE public.player_words DISABLE ROW LEVEL SECURITY;

-- Asegurarse de que la tabla esté en el schema cache de PostgREST
COMMENT ON TABLE public.player_words IS 'Palabras encontradas por cada jugador en cada ronda de una partida multijugador';
