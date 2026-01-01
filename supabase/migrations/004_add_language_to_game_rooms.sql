-- Agregar columna de idioma a game_rooms
ALTER TABLE game_rooms 
ADD COLUMN IF NOT EXISTS language TEXT NOT NULL DEFAULT 'es' CHECK (language IN ('es', 'en', 'fr'));

-- Crear índice para mejorar búsquedas por idioma
CREATE INDEX IF NOT EXISTS idx_game_rooms_language ON game_rooms(language);





