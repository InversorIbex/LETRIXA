-- Tabla de perfiles de usuario
CREATE TABLE IF NOT EXISTS profiles (
  id UUID PRIMARY KEY REFERENCES auth.users(id) ON DELETE CASCADE,
  name TEXT NOT NULL,
  avatar TEXT NOT NULL,
  country TEXT,
  total_points INTEGER DEFAULT 0,
  wins INTEGER DEFAULT 0,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabla de salas de juego
CREATE TABLE IF NOT EXISTS game_rooms (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  code TEXT UNIQUE NOT NULL,
  host_id TEXT NOT NULL,
  board_size INTEGER NOT NULL CHECK (board_size IN (4, 5, 6)),
  status TEXT NOT NULL DEFAULT 'waiting' CHECK (status IN ('waiting', 'playing', 'finished')),
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  updated_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabla de jugadores en salas
CREATE TABLE IF NOT EXISTS room_players (
  room_code TEXT NOT NULL REFERENCES game_rooms(code) ON DELETE CASCADE,
  player_id TEXT NOT NULL,
  player_name TEXT NOT NULL,
  player_avatar TEXT NOT NULL,
  joined_at TIMESTAMP WITH TIME ZONE DEFAULT NOW(),
  PRIMARY KEY (room_code, player_id)
);

-- Tabla de rondas de juego
CREATE TABLE IF NOT EXISTS game_rounds (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_code TEXT NOT NULL REFERENCES game_rooms(code) ON DELETE CASCADE,
  round_number INTEGER NOT NULL,
  board JSONB NOT NULL,
  started_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Tabla de resultados de partidas
CREATE TABLE IF NOT EXISTS game_results (
  id UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  room_code TEXT NOT NULL REFERENCES game_rooms(code) ON DELETE CASCADE,
  player_id TEXT NOT NULL,
  points INTEGER NOT NULL DEFAULT 0,
  words_found INTEGER DEFAULT 0,
  longest_word TEXT,
  created_at TIMESTAMP WITH TIME ZONE DEFAULT NOW()
);

-- Índices para mejorar rendimiento
CREATE INDEX IF NOT EXISTS idx_game_rooms_code ON game_rooms(code);
CREATE INDEX IF NOT EXISTS idx_game_rooms_status ON game_rooms(status);
CREATE INDEX IF NOT EXISTS idx_room_players_room_code ON room_players(room_code);
CREATE INDEX IF NOT EXISTS idx_game_results_player_id ON game_results(player_id);
CREATE INDEX IF NOT EXISTS idx_game_results_created_at ON game_results(created_at);
CREATE INDEX IF NOT EXISTS idx_profiles_total_points ON profiles(total_points DESC);

-- Función para actualizar updated_at
CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Triggers para updated_at
CREATE TRIGGER update_profiles_updated_at
  BEFORE UPDATE ON profiles
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_game_rooms_updated_at
  BEFORE UPDATE ON game_rooms
  FOR EACH ROW
  EXECUTE FUNCTION update_updated_at_column();

-- Función para actualizar estadísticas del perfil
CREATE OR REPLACE FUNCTION update_player_stats()
RETURNS TRIGGER AS $$
BEGIN
  -- Actualizar puntos totales y victorias del jugador
  UPDATE profiles
  SET 
    total_points = total_points + NEW.points,
    wins = CASE 
      WHEN NEW.points = (SELECT MAX(points) FROM game_results WHERE room_code = NEW.room_code)
      THEN wins + 1
      ELSE wins
    END
  WHERE id::TEXT = NEW.player_id;
  
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Trigger para actualizar stats cuando se inserta un resultado
CREATE TRIGGER update_stats_on_result
  AFTER INSERT ON game_results
  FOR EACH ROW
  EXECUTE FUNCTION update_player_stats();

-- Políticas RLS (Row Level Security)
ALTER TABLE profiles ENABLE ROW LEVEL SECURITY;
ALTER TABLE game_rooms ENABLE ROW LEVEL SECURITY;
ALTER TABLE room_players ENABLE ROW LEVEL SECURITY;
ALTER TABLE game_rounds ENABLE ROW LEVEL SECURITY;
ALTER TABLE game_results ENABLE ROW LEVEL SECURITY;

-- Políticas para profiles
CREATE POLICY "Profiles are viewable by everyone"
  ON profiles FOR SELECT
  USING (true);

CREATE POLICY "Users can update their own profile"
  ON profiles FOR UPDATE
  USING (auth.uid() = id);

-- Políticas para game_rooms
CREATE POLICY "Game rooms are viewable by everyone"
  ON game_rooms FOR SELECT
  USING (true);

CREATE POLICY "Anyone can create game rooms"
  ON game_rooms FOR INSERT
  WITH CHECK (true);

CREATE POLICY "Anyone can update game rooms"
  ON game_rooms FOR UPDATE
  USING (true);

-- Políticas para room_players
CREATE POLICY "Room players are viewable by everyone"
  ON room_players FOR SELECT
  USING (true);

CREATE POLICY "Anyone can join rooms"
  ON room_players FOR INSERT
  WITH CHECK (true);

-- Políticas para game_rounds
CREATE POLICY "Game rounds are viewable by everyone"
  ON game_rounds FOR SELECT
  USING (true);

CREATE POLICY "Anyone can create game rounds"
  ON game_rounds FOR INSERT
  WITH CHECK (true);

-- Políticas para game_results
CREATE POLICY "Game results are viewable by everyone"
  ON game_results FOR SELECT
  USING (true);

CREATE POLICY "Anyone can create game results"
  ON game_results FOR INSERT
  WITH CHECK (true);






