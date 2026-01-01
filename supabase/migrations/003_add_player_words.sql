-- Tabla para guardar palabras encontradas por cada jugador en cada ronda
CREATE TABLE IF NOT EXISTS player_words (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_code TEXT NOT NULL REFERENCES game_rooms(code) ON DELETE CASCADE,
  round_number INTEGER NOT NULL,
  player_id TEXT NOT NULL,
  word TEXT NOT NULL,
  found_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  UNIQUE(room_code, round_number, player_id, word)
);

-- Índice para mejorar rendimiento
CREATE INDEX IF NOT EXISTS idx_player_words_room_round ON player_words(room_code, round_number);
CREATE INDEX IF NOT EXISTS idx_player_words_player ON player_words(player_id);

-- Política RLS
ALTER TABLE player_words ENABLE ROW LEVEL SECURITY;

CREATE POLICY "Player words are viewable by everyone"
  ON player_words FOR SELECT
  USING (true);

CREATE POLICY "Anyone can insert player words"
  ON player_words FOR INSERT
  WITH CHECK (true);






